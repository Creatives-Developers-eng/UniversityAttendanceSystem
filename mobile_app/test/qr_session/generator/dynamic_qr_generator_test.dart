import 'package:flutter_test/flutter_test.dart';
import '../../../lib/qr_session/generator/qr_payload.dart';
import '../../../lib/qr_session/generator/dynamic_qr_generator.dart';

void main() {
  group('Dynamic QR Generator Tests', () {
    test('QrPayload signature generation and validation', () {
      final sessionId = 'test-session-uuid';
      final challenge = 'random-nonce';
      final issuedAt = 1000;
      final expiresAt = 6000;
      final host = '192.168.1.5';
      final port = 8080;
      final sessionToken = 'secret-token';

      final signature = QrPayload.generateSignature(
        sessionId: sessionId,
        challenge: challenge,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
        host: host,
        port: port,
        sessionToken: sessionToken,
      );

      final payload = QrPayload(
        sessionId: sessionId,
        challenge: challenge,
        issuedAt: issuedAt,
        expiresAt: expiresAt,
        host: host,
        port: port,
        sessionToken: sessionToken,
        signature: signature,
      );

      final encoded = payload.toBase64EncodedString();
      final decoded = QrPayload.fromBase64EncodedString(encoded);

      expect(decoded.sessionId, sessionId);
      expect(decoded.signature, signature);
      
      // Verify signature manually
      final expectedSignature = QrPayload.generateSignature(
        sessionId: decoded.sessionId,
        challenge: decoded.challenge,
        issuedAt: decoded.issuedAt,
        expiresAt: decoded.expiresAt,
        host: decoded.host,
        port: decoded.port,
        sessionToken: decoded.sessionToken,
      );
      
      expect(decoded.signature, expectedSignature);
    });

    test('DynamicQrGenerator emits new payloads periodically', () async {
      final generator = DynamicQrGenerator();
      
      final payloads = <String>[];
      final subscription = generator.qrStream.listen((data) {
        payloads.add(data);
      });

      // Start generation with a very short interval for testing
      generator.startGeneration(
        sessionId: 'session-123',
        host: '127.0.0.1',
        port: 8080,
        sessionToken: 'token-abc',
        refreshInterval: const Duration(milliseconds: 100),
      );

      // Wait for a few emissions
      await Future.delayed(const Duration(milliseconds: 350));
      
      generator.stop();
      await subscription.cancel();

      // Should have generated at least 3 payloads (t=0, t=100, t=200, t=300)
      expect(payloads.length, greaterThanOrEqualTo(3));

      // Decode the first two and ensure they have different nonces
      final payload1 = QrPayload.fromBase64EncodedString(payloads[0]);
      final payload2 = QrPayload.fromBase64EncodedString(payloads[1]);

      expect(payload1.challenge, isNot(equals(payload2.challenge)));
      expect(payload1.issuedAt, isNot(equals(payload2.issuedAt)));
    });
  });
}
