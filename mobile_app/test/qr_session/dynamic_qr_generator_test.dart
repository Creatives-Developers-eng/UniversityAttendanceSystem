import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/qr_session/generator/dynamic_qr_generator.dart';
import 'package:mobile_app/qr_session/generator/qr_crypto.dart';
import 'package:mobile_app/qr_session/generator/qr_payload.dart';

void main() {
  group('Task 07: Dynamic QR Generator & HMAC Cryptography Tests', () {
    test('QrCrypto generates random nonces and accurate HMAC-SHA256 signatures', () {
      final nonce1 = QrCrypto.generateNonce(16);
      final nonce2 = QrCrypto.generateNonce(16);

      expect(nonce1.length, 32); // 16 bytes = 32 hex chars
      expect(nonce2.length, 32);
      expect(nonce1, isNot(equals(nonce2))); // High entropy randomness

      const secretKey = 'my-academic-secret-key';
      const message = 'session-101|192.168.43.1|8080|nonce123|1770854400000|15';

      final sig1 = QrCrypto.computeHmacSha256(secretKey, message);
      expect(sig1.length, 64); // SHA-256 = 64 hex chars

      expect(QrCrypto.verifyHmacSha256(secretKey, message, sig1), isTrue);
      expect(QrCrypto.verifyHmacSha256(secretKey, message, 'tampered-signature'), isFalse);
      expect(QrCrypto.verifyHmacSha256('wrong-key', message, sig1), isFalse);
    });

    test('QrPayload serialization, base64 encoding/decoding, and expiration check', () {
      const payload = QrPayload(
        sessionId: 'session-abc',
        serverIp: '192.168.43.1',
        port: 8080,
        nonce: 'nonce-xyz',
        timestamp: 100000,
        ttlSeconds: 15,
        signature: 'valid-sig-123',
      );

      // Expiration
      expect(payload.isExpired(105000), isFalse); // 5s elapsed < 15s
      expect(payload.isExpired(120000), isTrue); // 20s elapsed > 15s

      // Base64 encoding
      final encoded = payload.toEncodedString();
      final decoded = QrPayload.fromEncodedString(encoded);

      expect(decoded, isNotNull);
      expect(decoded!.sessionId, 'session-abc');
      expect(decoded.serverIp, '192.168.43.1');
      expect(decoded.port, 8080);
      expect(decoded.nonce, 'nonce-xyz');
      expect(decoded.signature, 'valid-sig-123');
    });

    test('DynamicQrGenerator emits initial payload, rotates periodically, and verifies authenticity', () async {
      final generator = DynamicQrGenerator(
        sessionId: 'sess-dynamic-1',
        serverIp: '192.168.43.1',
        port: 8080,
        secretKey: 'top-secret-signing-key',
        ttlSeconds: 15,
        refreshInterval: const Duration(milliseconds: 50),
      );

      final List<QrPayload> payloads = [];
      generator.qrStream.listen(payloads.add);

      generator.start();
      expect(generator.isGenerating, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 130));

      expect(payloads.length, greaterThanOrEqualTo(2));
      expect(payloads[0].nonce, isNot(equals(payloads[1].nonce))); // Each rotation has new Nonce

      // Verify authentic payload
      final valid = generator.verifyPayload(payloads.first);
      expect(valid, isTrue);

      // Verify tampered payload (modified IP)
      final tampered = QrPayload(
        sessionId: payloads.first.sessionId,
        serverIp: '10.0.0.99', // Tampered!
        port: payloads.first.port,
        nonce: payloads.first.nonce,
        timestamp: payloads.first.timestamp,
        ttlSeconds: payloads.first.ttlSeconds,
        signature: payloads.first.signature,
      );
      expect(generator.verifyPayload(tampered), isFalse);

      generator.stop();
      generator.dispose();
      expect(generator.isGenerating, isFalse);
    });
  });
}
