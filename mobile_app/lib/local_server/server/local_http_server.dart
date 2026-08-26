import 'dart:async';
import 'dart:io';
import '../port/port_manager.dart';
import 'http_router.dart';

typedef AttendanceHandler = FutureOr<void> Function(
  HttpRequest request,
  Map<String, dynamic>? body,
);

/// Embedded HTTP Server hosted locally on the delegate device during attendance sessions.
/// Operates 100% offline without external dependencies or internet connectivity.
class LocalHttpServer {
  final PortManager _portManager;
  final HttpRouter _router;

  HttpServer? _server;
  int? _boundPort;
  String? _boundAddress;
  AttendanceHandler? _attendanceHandler;
  String _sessionMode = 'dynamic_qr'; // 'dynamic_qr' | 'direct_biometric'
  String? _activeSessionId;

  LocalHttpServer({
    PortManager? portManager,
    HttpRouter? router,
  })  : _portManager = portManager ?? PortManager(),
        _router = router ?? HttpRouter() {
    _registerDefaultRoutes();
  }

  /// The underlying HTTP Router
  HttpRouter get router => _router;

  /// Whether the embedded HTTP server is actively running and listening
  bool get isListening => _server != null;

  /// The actual TCP port bound by the server
  int? get port => _boundPort;

  /// The host IP address bound by the server
  String? get address => _boundAddress;

  /// The active attendance session ID (if assigned)
  String? get activeSessionId => _activeSessionId;

  /// Current session mode
  String get sessionMode => _sessionMode;

  /// Full local base URL
  String? get baseUrl =>
      _boundAddress != null && _boundPort != null
          ? 'http://$_boundAddress:$_boundPort'
          : null;

  /// Sets the active session details
  void setSessionContext({required String sessionId, String mode = 'dynamic_qr'}) {
    _activeSessionId = sessionId;
    _sessionMode = mode;
  }

  /// Configures custom attendance submission handler
  void setAttendanceHandler(AttendanceHandler handler) {
    _attendanceHandler = handler;
  }

  void _registerDefaultRoutes() {
    // 1. Health Check Endpoint
    _router.get('/local/v1/health', (request, body) async {
      await HttpRouter.sendJson(
        request,
        HttpStatus.ok,
        {
          'status': 'ONLINE',
          'server_time': DateTime.now().millisecondsSinceEpoch,
          'version': '1.0.0',
          'session_id': _activeSessionId,
          'mode': _sessionMode,
        },
      );
    });

    // 2. Server Status Endpoint
    _router.get('/local/v1/status', (request, body) async {
      await HttpRouter.sendJson(
        request,
        HttpStatus.ok,
        {
          'status': 'ONLINE',
          'is_listening': isListening,
          'bound_port': _boundPort,
          'session_id': _activeSessionId,
          'mode': _sessionMode,
          'server_time': DateTime.now().millisecondsSinceEpoch,
        },
      );
    });

    // 3. Attendance Submission Endpoint
    _router.post('/local/v1/attendance', (request, body) async {
      if (_attendanceHandler != null) {
        await _attendanceHandler!(request, body);
      } else {
        // Default receiver when no queue/worker is attached yet
        if (body == null) {
          await HttpRouter.sendJson(
            request,
            HttpStatus.badRequest,
            {
              'status': 'REJECTED',
              'error_code': 'EMPTY_PAYLOAD',
              'message': 'Attendance payload cannot be empty',
            },
          );
          return;
        }

        await HttpRouter.sendJson(
          request,
          HttpStatus.ok,
          {
            'status': 'SUCCESS',
            'request_id': body['request_id'] ?? 'N/A',
            'request_state': 'Accepted',
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          },
        );
      }
    });
  }

  /// Starts the embedded HTTP Server on the specified or auto-discovered port.
  /// Defaults to searching for an open port in range 8080..8090.
  Future<int> start({
    int? port,
    String address = '0.0.0.0',
  }) async {
    if (isListening) {
      return _boundPort!;
    }

    final int targetPort = port ?? await _portManager.findAvailablePort(address: address);

    try {
      _server = await HttpServer.bind(
        address,
        targetPort,
        shared: false,
      );

      _boundPort = _server!.port;
      _boundAddress = address;

      // Handle requests concurrently
      _server!.listen(
        (HttpRequest request) {
          _router.handle(request);
        },
        onError: (error) {
          // Log socket errors gracefully
        },
        cancelOnError: false,
      );

      return _boundPort!;
    } catch (e) {
      await stop(force: true);
      rethrow;
    }
  }

  /// Gracefully or forcefully stops the embedded HTTP Server
  Future<void> stop({bool force = false}) async {
    if (_server != null) {
      await _server!.close(force: force);
      _server = null;
    }
    _boundPort = null;
    _boundAddress = null;
  }
}
