import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/client/local_attendance_request.dart';
import '../../../lib/local_server/auth/auth_result.dart';
import '../../../lib/local_server/auth/local_request_authorizer.dart';

void main() {
  group('LocalRequestAuthorizer Tests', () {
    const secretKey = 'super_secret_session_key';
    
    late LocalRequestAuthorizer authorizer;
    final Map<String, String> mockDeviceDb = {
      'student_123': 'device_abc',
    };

    setUp(() {
      authorizer = LocalRequestAuthorizer(
        secretKey: secretKey,
        getRegisteredDevice: (studentId) async {
          return mockDeviceDb[studentId];
        },
      );
    });

    String generateValidSignature(LocalAttendanceRequest request) {
      final payload = '${request.requestId}:${request.sessionId}:${request.studentId}:${request.deviceIdentifier}:${request.nonce}:${request.timestamp}';
      final hmac = Hmac(sha256, utf8.encode(secretKey));
      return hmac.convert(utf8.encode(payload)).toString();
    }

    test('authorize returns authorized for valid device and valid signature', () async {
      final request = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'student_123',
        deviceIdentifier: 'device_abc',
        nonce: 'nonce_1',
        timestamp: 1000000,
      );

      final signature = generateValidSignature(request);
      final result = await authorizer.authorize(request, signature);

      expect(result.isAuthorized, isTrue);
      expect(result.status, AuthStatus.authorized);
    });

    test('authorize returns unauthorizedDevice for unregistered student', () async {
      final request = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'student_UNKNOWN',
        deviceIdentifier: 'device_abc',
        nonce: 'nonce_1',
        timestamp: 1000000,
      );

      final signature = generateValidSignature(request);
      final result = await authorizer.authorize(request, signature);

      expect(result.isAuthorized, isFalse);
      expect(result.status, AuthStatus.unauthorizedDevice);
    });

    test('authorize returns unauthorizedDevice for mismatched device', () async {
      final request = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'student_123',
        deviceIdentifier: 'device_WRONG',
        nonce: 'nonce_1',
        timestamp: 1000000,
      );

      final signature = generateValidSignature(request);
      final result = await authorizer.authorize(request, signature);

      expect(result.isAuthorized, isFalse);
      expect(result.status, AuthStatus.unauthorizedDevice);
    });

    test('authorize returns unauthorizedSignature for tampered payload', () async {
      final validRequest = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'student_123',
        deviceIdentifier: 'device_abc',
        nonce: 'nonce_1',
        timestamp: 1000000,
      );

      // Generate signature for the VALID request
      final validSignature = generateValidSignature(validRequest);

      // Now the attacker tampers with the request (changes timestamp)
      final tamperedRequest = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'student_123', // Same student
        deviceIdentifier: 'device_abc', // Same device
        nonce: 'nonce_1',
        timestamp: 9999999, // Tampered time!
      );

      // The attacker sends the valid signature they intercepted, but with a tampered request
      final result = await authorizer.authorize(tamperedRequest, validSignature);

      expect(result.isAuthorized, isFalse);
      expect(result.status, AuthStatus.unauthorizedSignature);
    });
  });
}
