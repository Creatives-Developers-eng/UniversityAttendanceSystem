import 'dart:async';
import 'dart:io';
import '../../attendance_queue/attendance_queue.dart';
import '../../attendance_queue/idempotency/idempotency_cache.dart';
import '../../attendance_queue/queue_item.dart';
import '../../attendance_queue/queue_worker.dart';
import '../../core/sync/sync_payload_dto.dart';
import '../../core/sync/sync_queue_service.dart';
import '../../local_network/discovery/discovery_broadcaster.dart';
import '../../local_network/discovery/service_beacon.dart';
import '../../local_network/network_manager.dart';
import '../../local_server/auth/local_request_authorizer.dart';
import '../../local_server/lifecycle/graceful_shutdown_handler.dart';
import '../../local_server/models/local_attendance_request.dart';
import '../../local_server/port/port_manager.dart';
import '../../local_server/server/http_router.dart';
import '../../local_server/server/local_http_server.dart';
import '../../qr_session/generator/dynamic_qr_generator.dart';
import '../../qr_session/generator/qr_payload.dart';
import '../../qr_session/guard/session_guard.dart';
import '../../qr_session/lifecycle/session_state.dart';
import '../../qr_session/lifecycle/session_state_machine.dart';
import '../models/delegate_session_model.dart';
import 'delegate_service.dart';

/// Master Coordinator bridging Mohammed Al-Aydarous's Local Server & QR engine
/// with Qahtan's Central Sync Pipeline and Delegate UI
class DelegateLocalSessionCoordinator {
  static final DelegateLocalSessionCoordinator _instance =
      DelegateLocalSessionCoordinator._internal();
  factory DelegateLocalSessionCoordinator() => _instance;
  DelegateLocalSessionCoordinator._internal();

  final DelegateService _delegateService = DelegateService();
  final SyncQueueService _syncQueueService = SyncQueueService();

  // Active session components
  SessionStateMachine? _stateMachine;
  LocalHttpServer? _httpServer;
  DiscoveryBroadcaster? _broadcaster;
  DynamicQrGenerator? _qrGenerator;
  AttendanceQueue? _queue;
  QueueWorker? _worker;
  IdempotencyCache? _idempotencyCache;
  LocalRequestAuthorizer? _authorizer;
  SessionGuard? _sessionGuard;
  GracefulShutdownHandler? _shutdownHandler;

  String? _currentSessionId;
  String? _serverIp;
  int? _serverPort;

  // Streams for UI updates
  final StreamController<QrPayload> _qrStreamController =
      StreamController<QrPayload>.broadcast();
  final StreamController<int> _attendanceCountController =
      StreamController<int>.broadcast();

  Stream<QrPayload> get onQrPayloadRotated => _qrStreamController.stream;
  Stream<int> get onAttendanceCountChanged => _attendanceCountController.stream;

  bool get isSessionRunning =>
      _stateMachine?.currentState == LocalSessionState.running;

  String? get currentSessionId => _currentSessionId;
  String? get serverIp => _serverIp;
  int? get serverPort => _serverPort;

  /// Starts the entire local server infrastructure for a delegate attendance session
  Future<bool> startLocalSession({
    required DelegateSessionModel session,
    String? sessionSecretKey,
  }) async {
    _currentSessionId = session.sessionId;
    final secret = sessionSecretKey ?? 'uas-session-key-${session.sessionId}';

    // 1. Resolve Local Hotspot IP Address
    _serverIp = await NetworkManager().getPrimaryLocalIp();

    // 2. Initialize Session State Machine
    final context = LocalSessionContext(
      sessionId: session.sessionId,
      subjectId: session.courseId,
      sectionId: session.sectionNumber,
      delegateId: 'del-current',
      createdAt: DateTime.now(),
      mode: 'dynamic_qr',
    );
    _stateMachine = SessionStateMachine(initialContext: context);
    await _stateMachine!.start();

    // 3. Initialize Idempotency Cache & Port Manager
    _idempotencyCache = IdempotencyCache();
    _serverPort = await PortManager().findAvailablePort();

    // 4. Fetch Roster for Local Authorization
    final roster = await _delegateService.getSessionRoster(session.sessionId);
    final enrolledIds = roster.map((r) => r.studentId).toSet();

    _authorizer = LocalRequestAuthorizer(
      expectedSessionToken: session.qrToken,
      enrolledStudentIds: enrolledIds,
      serverSecretKey: secret,
    );

    _sessionGuard = SessionGuard(
      stateMachine: _stateMachine!,
      expectedSessionToken: session.qrToken,
    );

    // 5. Initialize In-Memory FIFO Queue & Worker
    _queue = AttendanceQueue(maxCapacity: 500);
    _worker = QueueWorker(
      queue: _queue!,
      processor: _processIncomingAttendanceRequest,
    );
    _worker!.start();

    // 6. Setup Embedded HTTP Server & Endpoints
    _httpServer = LocalHttpServer();
    _httpServer!.setSessionContext(
      sessionId: session.sessionId,
      mode: 'dynamic_qr',
    );

    _httpServer!.setAttendanceHandler((req, body) async {
      if (body == null) {
        await HttpRouter.sendJson(
          req,
          HttpStatus.badRequest,
          const LocalAttendanceResponse(
            status: 'REJECTED',
            requestId: '',
            requestState: 'Rejected',
            timestamp: 0,
            errorCode: 'MISSING_REQUEST_BODY',
          ).toJson(),
        );
        return;
      }

      final attendanceReq = LocalAttendanceRequest.fromJson(body);

      // A. Guard Check (Replay / State / Stale)
      final guardCheck = _sessionGuard!.validateIncomingRequest(
        targetSessionId: attendanceReq.sessionId,
        requestTimestamp: attendanceReq.timestamp,
        sessionToken: req.headers.value('X-Session-Token'),
      );

      if (!guardCheck.isValid) {
        await HttpRouter.sendJson(
          req,
          HttpStatus.forbidden,
          LocalAttendanceResponse.rejected(
            requestId: attendanceReq.requestId,
            errorCode: guardCheck.errorCode ?? 'GUARD_REJECTED',
            message: guardCheck.errorMessage ?? 'Request rejected by session guard',
          ).toJson(),
        );
        return;
      }

      // B. Authorization Check (Device Binding / Roster)
      final authCheck = _authorizer!.authorizeRequest(
        request: attendanceReq,
        requestSessionToken: req.headers.value('X-Session-Token'),
      );

      if (!authCheck.isAuthorized) {
        await HttpRouter.sendJson(
          req,
          HttpStatus.forbidden,
          LocalAttendanceResponse.rejected(
            requestId: attendanceReq.requestId,
            errorCode: authCheck.errorCode ?? 'AUTH_REJECTED',
            message: authCheck.errorMessage ?? 'Authorization check failed',
          ).toJson(),
        );
        return;
      }

      // C. Idempotency Check
      if (_idempotencyCache!.hasRequestId(attendanceReq.requestId)) {
        final cached = _idempotencyCache!.getCachedResponse(attendanceReq.requestId);
        await HttpRouter.sendJson(req, HttpStatus.ok, cached?.toJson() ?? {});
        return;
      }

      if (_idempotencyCache!.hasStudentAttended(
        studentId: attendanceReq.studentId,
        sessionId: attendanceReq.sessionId,
      )) {
        await HttpRouter.sendJson(
          req,
          HttpStatus.conflict,
          LocalAttendanceResponse.duplicate(requestId: attendanceReq.requestId).toJson(),
        );
        return;
      }

      // D. Process & Enqueue
      final response = await _processIncomingAttendanceRequest(attendanceReq);

      if (response.isSuccess) {
        _queue!.enqueue(
          QueueItem(
            id: attendanceReq.requestId,
            request: attendanceReq,
            state: QueueItemState.accepted,
            enqueuedAt: DateTime.now(),
            response: response,
          ),
        );
      }

      await HttpRouter.sendJson(
        req,
        response.isSuccess ? HttpStatus.ok : HttpStatus.badRequest,
        response.toJson(),
      );
    });

    await _httpServer!.start(
      address: _serverIp!,
      port: _serverPort!,
    );

    // 7. Start Dynamic QR Generator & Rotator
    _qrGenerator = DynamicQrGenerator(
      sessionId: session.sessionId,
      serverIp: _serverIp!,
      port: _serverPort!,
      secretKey: secret,
      refreshInterval: const Duration(seconds: 10),
    );

    _qrGenerator!.qrStream.listen((payload) {
      if (!_qrStreamController.isClosed) {
        _qrStreamController.add(payload);
      }
    });

    _qrGenerator!.start();

    // 8. Start UDP Beacon Broadcaster
    _broadcaster = DiscoveryBroadcaster();
    final beacon = ServiceBeacon(
      sessionId: session.sessionId,
      serverIp: _serverIp!,
      port: _serverPort!,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );

    await _broadcaster!.startBroadcasting(beacon: beacon);

    // 9. Setup Shutdown Handler
    _shutdownHandler = GracefulShutdownHandler(
      stateMachine: _stateMachine!,
      queue: _queue!,
      worker: _worker!,
      server: _httpServer!,
      broadcaster: _broadcaster!,
      qrGenerator: _qrGenerator!,
    );

    return true;
  }

  Future<LocalAttendanceResponse> _processIncomingAttendanceRequest(
    LocalAttendanceRequest request,
  ) async {
    final sig = _authorizer!.generateConfirmationSignature(
      requestId: request.requestId,
      studentId: request.studentId,
      timestamp: request.timestamp,
    );

    final acceptedResponse = LocalAttendanceResponse.accepted(
      requestId: request.requestId,
      confirmationSignature: sig,
    );

    _idempotencyCache!.recordSuccess(
      requestId: request.requestId,
      studentId: request.studentId,
      sessionId: request.sessionId,
      nonce: request.nonce,
      response: acceptedResponse,
    );

    // Update Live Roster State in DelegateService
    await _delegateService.updateStudentAttendance(
      sessionId: request.sessionId,
      studentId: request.studentId,
      newState: 'Present',
    );

    // Queue for Central Sync Pipeline
    final syncItem = AttendanceSyncItem(
      recordId: 'sync-rec-${request.requestId}',
      sessionId: request.sessionId,
      studentId: request.studentId,
      studentNumber: request.studentId,
      attendanceState: 'Present',
      attendanceMethod: request.attendanceMethod,
      deviceFingerprint: request.deviceIdentifier,
      timestamp: DateTime.fromMillisecondsSinceEpoch(request.timestamp),
    );
    await _syncQueueService.enqueue(syncItem);

    if (!_attendanceCountController.isClosed) {
      _attendanceCountController.add(_idempotencyCache!.totalStudentsAttended);
    }

    return acceptedResponse;
  }

  /// Gracefully closes the session, drains pending items, stops server and triggers sync
  Future<FlushResult?> closeLocalSession() async {
    if (_shutdownHandler == null) return null;

    final result = await _shutdownHandler!.shutdownSession();

    // Prepare batch for central sync
    await _syncQueueService.prepareNextBatch();

    return result;
  }
}
