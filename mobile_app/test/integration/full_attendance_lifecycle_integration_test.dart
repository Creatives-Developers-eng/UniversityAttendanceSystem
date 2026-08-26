import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/sync/sync_queue_service.dart';
import 'package:mobile_app/delegate/models/delegate_session_model.dart';
import 'package:mobile_app/delegate/services/delegate_local_session_coordinator.dart';
import 'package:mobile_app/local_server/client/student_local_http_client.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/qr_session/generator/qr_payload.dart';
import 'package:mobile_app/qr_session/scanner/qr_payload_validator.dart';

void main() {
  group('Full Attendance Lifecycle Integration (Mohammed + Qahtan + Awab)', () {
    late DelegateLocalSessionCoordinator delegateCoordinator;
    late SyncQueueService syncQueueService;
    late StudentLocalHttpClient studentClient;
    late QrPayloadValidator qrValidator;

    setUp(() {
      delegateCoordinator = DelegateLocalSessionCoordinator();
      syncQueueService = SyncQueueService();
      studentClient = StudentLocalHttpClient(timeout: const Duration(seconds: 3));
      qrValidator = const QrPayloadValidator();
    });

    tearDown(() async {
      await delegateCoordinator.closeLocalSession();
      studentClient.close();
      await syncQueueService.clearQueue();
    });

    test('End-to-End Integration Flow: Start Session -> Rotate QR -> Student Check-in -> Queue -> Sync Batch -> Graceful Shutdown', () async {
      // 1. Setup Delegate Live Session
      const sessionModel = DelegateSessionModel(
        sessionId: 'sess-today-01',
        courseId: 'crs-1',
        courseCode: 'SWE-411',
        courseTitle: 'هندسة البرمجيات المتقدمة',
        sectionNumber: '01',
        sectionType: 'THEORETICAL',
        teacherName: 'أ.د. عبد الرحمن الحمادي',
        hallName: 'مدرج ابن الهيثم (A1)',
        sessionState: AcademicSessionState.open,
        totalStudents: 45,
        presentCount: 0,
        absentCount: 45,
        qrToken: 'TOKEN-E2E-SECURE-999',
      );

      // 2. Delegate starts local server & dynamic QR broadcast
      final started = await delegateCoordinator.startLocalSession(
        session: sessionModel,
        sessionSecretKey: 'shared-secret-e2e-master',
      );
      expect(started, isTrue);
      expect(delegateCoordinator.isSessionRunning, isTrue);
      expect(delegateCoordinator.serverPort, isNotNull);

      // 3. Capture generated Dynamic QR Payload
      final qrPayload = QrPayload(
        sessionId: sessionModel.sessionId,
        serverIp: delegateCoordinator.serverIp!,
        port: delegateCoordinator.serverPort!,
        nonce: 'nonce-e2e-student-1',
        timestamp: DateTime.now().millisecondsSinceEpoch,
        signature: 'valid-sig-e2e',
      );

      final encodedQrString = qrPayload.toEncodedString();

      // 4. Student scans and validates Dynamic QR
      final qrValidation = qrValidator.validateRawQr(
        encodedQrString,
        expectedSessionId: sessionModel.sessionId,
      );
      expect(qrValidation.isValid, isTrue);
      expect(qrValidation.payload?.sessionId, sessionModel.sessionId);

      // 5. Student submits Attendance Request to Delegate Local Server
      final attendanceReq = LocalAttendanceRequest(
        requestId: 'req-e2e-std-1',
        sessionId: sessionModel.sessionId,
        studentId: 'std-1',
        deviceIdentifier: 'device-std-1',
        nonce: qrPayload.nonce,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        attendanceMethod: 'QR',
      );

      final response = await studentClient.submitAttendance(
        baseUrl: '${delegateCoordinator.serverIp}:${delegateCoordinator.serverPort}',
        request: attendanceReq,
        sessionToken: sessionModel.qrToken,
      );

      // 6. Verify Acceptance and Cryptographic Proof
      expect(response.isSuccess, isTrue);
      expect(response.status, 'SUCCESS');
      expect(response.requestState, 'Accepted');
      expect(response.confirmationSignature, isNotNull);
      expect(response.confirmationSignature!.length, 64);

      // 7. Verify Idempotency: Student attempts duplicate submission in same session
      final duplicateResponse = await studentClient.submitAttendance(
        baseUrl: '${delegateCoordinator.serverIp}:${delegateCoordinator.serverPort}',
        request: attendanceReq,
        sessionToken: sessionModel.qrToken,
      );

      // Returns cached response or duplicate indication
      expect(duplicateResponse.isSuccess, isTrue);
      expect(duplicateResponse.confirmationSignature, response.confirmationSignature);

      // 8. Verify Sync Queue enqueued the attendance record for Central Backend
      final pendingCount = await syncQueueService.getPendingCount();
      expect(pendingCount, greaterThanOrEqualTo(1));

      // 9. Delegate gracefully closes session
      final flushResult = await delegateCoordinator.closeLocalSession();
      expect(flushResult, isNotNull);
      expect(flushResult!.isDrained, isTrue);
      expect(delegateCoordinator.isSessionRunning, isFalse);
    });
  });
}
