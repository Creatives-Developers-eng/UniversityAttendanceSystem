import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_server/auth/local_request_authorizer.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';

void main() {
  group('Task 12: Local Request Authorizer & Device Verification Tests', () {
    late LocalRequestAuthorizer authorizer;

    setUp(() {
      authorizer = LocalRequestAuthorizer(
        expectedSessionToken: 'session-secret-token-123',
        enrolledStudentIds: {'std-100', 'std-200', 'std-300'},
        studentDeviceBindings: {
          'std-100': 'device-hw-uuid-100',
          'std-200': 'device-hw-uuid-200',
        },
        serverSecretKey: 'custom-server-secret',
      );
    });

    test('Authorizes request when student, token, and device binding match', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-auth-1',
        sessionId: 'session-live',
        studentId: 'std-100',
        deviceIdentifier: 'device-hw-uuid-100',
        nonce: 'nonce-123',
        timestamp: 1770854400000,
        attendanceMethod: 'QR',
      );

      final result = authorizer.authorizeRequest(
        request: request,
        requestSessionToken: 'session-secret-token-123',
      );

      expect(result.isAuthorized, isTrue);
      expect(result.errorCode, isNull);
    });

    test('Rejects request with invalid session token', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-auth-2',
        sessionId: 'session-live',
        studentId: 'std-100',
        deviceIdentifier: 'device-hw-uuid-100',
        nonce: 'nonce-123',
        timestamp: 1770854400000,
      );

      final result = authorizer.authorizeRequest(
        request: request,
        requestSessionToken: 'wrong-token',
      );

      expect(result.isAuthorized, isFalse);
      expect(result.errorCode, 'UNAUTHORIZED_SESSION_TOKEN');
    });

    test('Rejects request if student is not enrolled in section roster', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-auth-3',
        sessionId: 'session-live',
        studentId: 'std-999', // Not in {std-100, std-200, std-300}
        deviceIdentifier: 'device-hw-uuid-999',
        nonce: 'nonce-123',
        timestamp: 1770854400000,
      );

      final result = authorizer.authorizeRequest(
        request: request,
        requestSessionToken: 'session-secret-token-123',
      );

      expect(result.isAuthorized, isFalse);
      expect(result.errorCode, 'STUDENT_NOT_ENROLLED');
    });

    test('Rejects request if device identifier does not match registered device', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-auth-4',
        sessionId: 'session-live',
        studentId: 'std-100',
        deviceIdentifier: 'foreign-stolen-device-uuid', // Registered is device-hw-uuid-100
        nonce: 'nonce-123',
        timestamp: 1770854400000,
      );

      final result = authorizer.authorizeRequest(
        request: request,
        requestSessionToken: 'session-secret-token-123',
      );

      expect(result.isAuthorized, isFalse);
      expect(result.errorCode, 'DEVICE_MISMATCH');
    });

    test('Rejects biometric method if biometricHash is missing', () {
      const request = LocalAttendanceRequest(
        requestId: 'req-auth-5',
        sessionId: 'session-live',
        studentId: 'std-100',
        deviceIdentifier: 'device-hw-uuid-100',
        nonce: 'nonce-123',
        timestamp: 1770854400000,
        attendanceMethod: 'Biometric',
        biometricHash: null,
      );

      final result = authorizer.authorizeRequest(
        request: request,
        requestSessionToken: 'session-secret-token-123',
      );

      expect(result.isAuthorized, isFalse);
      expect(result.errorCode, 'MISSING_BIOMETRIC_DATA');
    });

    test('Generates and verifies cryptographic confirmation HMAC signature', () {
      final sig = authorizer.generateConfirmationSignature(
        requestId: 'req-conf-1',
        studentId: 'std-100',
        timestamp: 1770854400000,
      );

      expect(sig.length, 64);

      expect(
        authorizer.verifyConfirmationSignature(
          requestId: 'req-conf-1',
          studentId: 'std-100',
          timestamp: 1770854400000,
          signature: sig,
        ),
        isTrue,
      );

      expect(
        authorizer.verifyConfirmationSignature(
          requestId: 'req-conf-1',
          studentId: 'std-100',
          timestamp: 1770854400000,
          signature: 'invalid-signature',
        ),
        isFalse,
      );
    });
  });
}
