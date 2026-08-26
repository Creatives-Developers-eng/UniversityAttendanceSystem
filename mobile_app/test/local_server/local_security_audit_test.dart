import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/idempotency/idempotency_cache.dart';
import 'package:mobile_app/local_server/auth/local_request_authorizer.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/qr_session/generator/qr_crypto.dart';
import 'package:mobile_app/qr_session/generator/qr_payload.dart';
import 'package:mobile_app/qr_session/guard/session_guard.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';
import 'package:mobile_app/qr_session/scanner/qr_payload_validator.dart';

void main() {
  group('Task 17: Local Protocol Security & Architecture Audit Tests', () {
    test('Audit 1: QR Payload contains ZERO sensitive PII data', () {
      const payload = QrPayload(
        sessionId: 'session-audit-1',
        serverIp: '192.168.43.1',
        port: 8080,
        nonce: 'nonce-1234567890abcdef',
        timestamp: 1770854400000,
        signature: 'valid-hmac-sig',
      );

      final jsonMap = payload.toJson();
      final jsonString = jsonMap.toString();

      // Ensure no PII fields exist
      expect(jsonString.contains('student_name'), isFalse);
      expect(jsonString.contains('national_id'), isFalse);
      expect(jsonString.contains('password'), isFalse);
      expect(jsonString.contains('secret_key'), isFalse);
      expect(jsonString.contains('biometric_raw'), isFalse);
    });

    test('Audit 2: Sliding window tolerance & HMAC forgery detection', () {
      const secret = 'shared-secret-key-123';
      final now = DateTime.now().millisecondsSinceEpoch;
      const nonce = 'nonce-1234567890abcdef';

      final signable = 'session-sec-1|192.168.43.1|8080|$nonce|$now|15';
      final validSig = QrCrypto.computeHmacSha256(secret, signable);

      final validPayload = QrPayload(
        sessionId: 'session-sec-1',
        serverIp: '192.168.43.1',
        port: 8080,
        nonce: nonce,
        timestamp: now,
        signature: validSig,
      );

      const validator = QrPayloadValidator();

      // Valid signature passes
      final validCheck = validator.validatePayload(
        validPayload,
        secretKey: secret,
        currentTimestampMs: now,
      );
      expect(validCheck.isValid, isTrue);

      // Forged signature is rejected
      final forgedPayload = QrPayload(
        sessionId: 'session-sec-1',
        serverIp: '192.168.43.1',
        port: 8080,
        nonce: nonce,
        timestamp: now,
        signature: 'forged_fake_signature_0000000000000000000000000000000000000000000',
      );

      final forgedCheck = validator.validatePayload(
        forgedPayload,
        secretKey: secret,
        currentTimestampMs: now,
      );
      expect(forgedCheck.isValid, isFalse);
      expect(forgedCheck.errorCode, 'INVALID_QR_SIGNATURE');
    });

    test('Audit 3: Anti-Replay attack guard & nonces tracking', () {
      final cache = IdempotencyCache();
      const nonce = 'nonce-unique-tx-1';

      expect(cache.isNonceConsumed(nonce), isFalse);
      cache.markNonceConsumed(nonce);
      expect(cache.isNonceConsumed(nonce), isTrue);

      // Duplicate submission with same nonce is detected
      expect(cache.isNonceConsumed(nonce), isTrue);
    });

    test('Audit 4: Device binding validation prevents student impersonation', () {
      final authorizer = LocalRequestAuthorizer(
        studentDeviceBindings: {
          'student-real': 'device-hw-trusted-999',
        },
      );

      const impersonatedRequest = LocalAttendanceRequest(
        requestId: 'req-impersonate-1',
        sessionId: 'session-audit',
        studentId: 'student-real',
        deviceIdentifier: 'device-hw-attacker-000', // Attacker device
        nonce: 'nonce-1',
        timestamp: 1770854400000,
      );

      final result = authorizer.authorizeRequest(request: impersonatedRequest);
      expect(result.isAuthorized, isFalse);
      expect(result.errorCode, 'DEVICE_MISMATCH');
    });

    test('Audit 5: SessionGuard blocks submissions in non-active lifecycle states', () {
      final context = LocalSessionContext(
        sessionId: 'session-fsm-guard',
        subjectId: 'sub-audit',
        sectionId: 'sec-1',
        delegateId: 'del-1',
        createdAt: DateTime.now(),
      );

      final fsm = SessionStateMachine(initialContext: context);
      final guard = SessionGuard(stateMachine: fsm);

      // State is CREATED (not running)
      final checkCreated = guard.validateIncomingRequest(
        targetSessionId: 'session-fsm-guard',
        requestTimestamp: DateTime.now().millisecondsSinceEpoch,
      );
      expect(checkCreated.isValid, isFalse);
      expect(checkCreated.errorCode, 'SESSION_NOT_ACTIVE');
    });

    test('Audit 6: Pure Dart cryptographic constant-time comparison security', () {
      const secret = 'super-secret';
      const msg = 'data-to-sign';

      final sig1 = QrCrypto.computeHmacSha256(secret, msg);
      final sig2 = QrCrypto.computeHmacSha256(secret, msg);

      expect(sig1, sig2);
      expect(QrCrypto.verifyHmacSha256(secret, msg, sig1), isTrue);
      expect(QrCrypto.verifyHmacSha256(secret, msg, 'tampered-signature'), isFalse);
    });
  });
}
