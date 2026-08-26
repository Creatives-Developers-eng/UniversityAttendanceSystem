import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_server/client/student_local_http_client.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/local_server/server/http_router.dart';
import 'package:mobile_app/local_server/server/local_http_server.dart';

void main() {
  group('Task 09: Student Local HTTP Client Tests', () {
    late LocalHttpServer server;
    late StudentLocalHttpClient client;
    late int serverPort;

    setUp(() async {
      server = LocalHttpServer();
      server.setSessionContext(sessionId: 'session-live-777', mode: 'dynamic_qr');
      serverPort = await server.start(address: '127.0.0.1');

      client = StudentLocalHttpClient(
        timeout: const Duration(seconds: 2),
      );
    });

    tearDown(() async {
      await server.stop(force: true);
      client.close(force: true);
    });

    test('LocalAttendanceRequest and LocalAttendanceResponse JSON serialization', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-uuid-1',
        sessionId: 'session-uuid-1',
        studentId: 'student-uuid-1',
        deviceIdentifier: 'device-fingerprint',
        nonce: 'nonce-1234567890',
        timestamp: 1770854400000,
        attendanceMethod: 'QR',
      );

      final json = request.toJson();
      expect(json['request_id'], 'req-uuid-1');
      expect(json['student_id'], 'student-uuid-1');

      final reconstructed = LocalAttendanceRequest.fromJson(json);
      expect(reconstructed.requestId, 'req-uuid-1');
      expect(reconstructed.attendanceMethod, 'QR');

      const response = LocalAttendanceResponse(
        status: 'SUCCESS',
        requestId: 'req-uuid-1',
        requestState: 'Accepted',
        timestamp: 1770854400500,
        confirmationSignature: 'sig-abc-123',
      );

      expect(response.isSuccess, isTrue);
      expect(response.toJson()['confirmation_signature'], 'sig-abc-123');
    });

    test('checkServerHealth and getServerStatus return true and valid map on live server', () async {
      final isHealthy = await client.checkServerHealth('127.0.0.1:$serverPort');
      expect(isHealthy, isTrue);

      final status = await client.getServerStatus('127.0.0.1:$serverPort');
      expect(status, isNotNull);
      expect(status!['status'], 'ONLINE');
      expect(status['session_id'], 'session-live-777');
    });

    test('submitAttendance successfully submits and parses Accepted response with headers', () async {
      String? capturedRequestIdHeader;
      String? capturedSessionTokenHeader;

      server.setAttendanceHandler((req, body) async {
        capturedRequestIdHeader = req.headers.value('X-Request-ID');
        capturedSessionTokenHeader = req.headers.value('X-Session-Token');

        await HttpRouter.sendJson(
          req,
          HttpStatus.ok,
          {
            'status': 'SUCCESS',
            'request_id': body?['request_id'],
            'request_state': 'Accepted',
            'timestamp': DateTime.now().millisecondsSinceEpoch,
            'confirmation_signature': 'valid-local-hmac-sig',
          },
        );
      });

      const request = LocalAttendanceRequest(
        requestId: 'req-attendance-999',
        sessionId: 'session-live-777',
        studentId: 'student-456',
        deviceIdentifier: 'hw-uuid-111',
        nonce: 'nonce-abcdef123456',
        timestamp: 1770854400000,
        attendanceMethod: 'QR',
      );

      final response = await client.submitAttendance(
        baseUrl: '127.0.0.1:$serverPort',
        request: request,
        sessionToken: 'secret-session-token',
      );

      expect(response.isSuccess, isTrue);
      expect(response.status, 'SUCCESS');
      expect(response.requestState, 'Accepted');
      expect(response.confirmationSignature, 'valid-local-hmac-sig');
      expect(capturedRequestIdHeader, 'req-attendance-999');
      expect(capturedSessionTokenHeader, 'secret-session-token');
    });

    test('submitAttendance handles network connection failure gracefully', () async {
      const request = LocalAttendanceRequest(
        requestId: 'req-fail-1',
        sessionId: 'session-none',
        studentId: 'student-none',
        deviceIdentifier: 'dev-none',
        nonce: 'nonce-none',
        timestamp: 1770854400000,
      );

      // Port 59999 is closed
      final response = await client.submitAttendance(
        baseUrl: '127.0.0.1:59999',
        request: request,
      );

      expect(response.isSuccess, isFalse);
      expect(response.status, 'REJECTED');
      expect(response.errorCode, anyOf(equals('SOCKET_ERROR'), equals('REQUEST_TIMEOUT')));
    });
  });
}
