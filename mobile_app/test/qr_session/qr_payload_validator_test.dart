import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/qr_session/generator/qr_crypto.dart';
import 'package:mobile_app/qr_session/generator/qr_payload.dart';
import 'package:mobile_app/qr_session/scanner/qr_payload_validator.dart';

void main() {
  group('Task 08: QR Client Scan & Validation Tests', () {
    const validator = QrPayloadValidator(maxTimeSkewToleranceMs: 20000);
    const secretKey = 'test-signing-key-123';
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    QrPayload createValidPayload({
      String sessionId = 'session-test-888',
      String serverIp = '192.168.43.1',
      int port = 8080,
      String? nonce,
      int? timestamp,
      int ttl = 15,
    }) {
      final n = nonce ?? QrCrypto.generateNonce(16);
      final ts = timestamp ?? nowMs;
      final signable = '$sessionId|$serverIp|$port|$n|$ts|$ttl';
      final sig = QrCrypto.computeHmacSha256(secretKey, signable);

      return QrPayload(
        sessionId: sessionId,
        serverIp: serverIp,
        port: port,
        nonce: n,
        timestamp: ts,
        ttlSeconds: ttl,
        signature: sig,
      );
    }

    test('Valid raw QR string is successfully parsed and validated', () {
      final payload = createValidPayload();
      final rawQr = payload.toEncodedString();

      final result = validator.validateRawQr(
        rawQr,
        expectedSessionId: 'session-test-888',
        secretKey: secretKey,
        currentTimestampMs: nowMs,
      );

      expect(result.isValid, isTrue);
      expect(result.payload?.sessionId, 'session-test-888');
      expect(result.payload?.serverIp, '192.168.43.1');
      expect(result.payload?.port, 8080);
    });

    test('Rejects empty or corrupted QR strings', () {
      final emptyResult = validator.validateRawQr('');
      expect(emptyResult.isValid, isFalse);
      expect(emptyResult.errorCode, 'EMPTY_QR_CONTENT');

      final corruptedResult = validator.validateRawQr('not-a-valid-base64-json');
      expect(corruptedResult.isValid, isFalse);
      expect(corruptedResult.errorCode, 'INVALID_QR_FORMAT');
    });

    test('Rejects QR code belonging to a different session', () {
      final payload = createValidPayload(sessionId: 'session-AAA');
      final result = validator.validatePayload(
        payload,
        expectedSessionId: 'session-BBB', // Expected BBB but got AAA
        currentTimestampMs: nowMs,
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'SESSION_ID_MISMATCH');
    });

    test('Rejects QR code with invalid network endpoint', () {
      final payload = createValidPayload(serverIp: '999.999.999.999');
      final result = validator.validatePayload(
        payload,
        currentTimestampMs: nowMs,
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'INVALID_NETWORK_ENDPOINT');
    });

    test('Rejects expired QR code exceeding tolerance time window', () {
      final expiredTimestamp = nowMs - 35000; // 35 seconds ago > 20s tolerance
      final payload = createValidPayload(timestamp: expiredTimestamp);

      final result = validator.validatePayload(
        payload,
        currentTimestampMs: nowMs,
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'EXPIRED_QR_CODE');
    });

    test('Rejects QR code with tampered signature', () {
      final payload = createValidPayload();
      final tampered = QrPayload(
        sessionId: payload.sessionId,
        serverIp: payload.serverIp,
        port: payload.port,
        nonce: payload.nonce,
        timestamp: payload.timestamp,
        ttlSeconds: payload.ttlSeconds,
        signature: 'tampered-or-fake-hmac-signature',
      );

      final result = validator.validatePayload(
        tampered,
        secretKey: secretKey,
        currentTimestampMs: nowMs,
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'INVALID_QR_SIGNATURE');
    });
  });
}
