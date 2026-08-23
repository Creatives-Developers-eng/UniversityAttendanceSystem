import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/qr_session/generator/qr_payload.dart';
import '../../../lib/qr_session/scanner/qr_validation_result.dart';
import '../../../lib/qr_session/scanner/qr_payload_validator.dart';

void main() {
  group('QR Payload Validator Tests', () {
    late QrPayloadValidator validator;
    late int currentTime;

    setUp(() {
      validator = QrPayloadValidator();
      currentTime = 1620000000000;
    });

    String createValidPayload({
      int? issuedAt,
      int? expiresAt,
      String? sessionId,
      String? sessionToken,
    }) {
      final iAt = issuedAt ?? currentTime;
      final eAt = expiresAt ?? currentTime + 5000;
      final sId = sessionId ?? 'session-123';
      final token = sessionToken ?? 'secret-token';
      
      final signature = QrPayload.generateSignature(
        sessionId: sId,
        challenge: 'nonce',
        issuedAt: iAt,
        expiresAt: eAt,
        host: '192.168.1.1',
        port: 8080,
        sessionToken: token,
      );

      final payload = QrPayload(
        sessionId: sId,
        challenge: 'nonce',
        issuedAt: iAt,
        expiresAt: eAt,
        host: '192.168.1.1',
        port: 8080,
        sessionToken: token,
        signature: signature,
      );
      
      return payload.toBase64EncodedString();
    }

    test('Valid payload passes validation', () {
      final base64Payload = createValidPayload();
      final result = validator.validate(base64Payload, currentTimeMs: currentTime);
      
      expect(result.isValid, isTrue);
      expect(result.status, equals(QrValidationStatus.valid));
      expect(result.payload, isNotNull);
    });

    test('Expired payload fails validation even within tolerance', () {
      // Created 10 seconds ago, expired 5 seconds ago
      final base64Payload = createValidPayload(
        issuedAt: currentTime - 10000,
        expiresAt: currentTime - 5000,
      );
      
      // We pass the current time which is 5 seconds AFTER expiration
      final result = validator.validate(base64Payload, currentTimeMs: currentTime);
      
      expect(result.isValid, isFalse);
      expect(result.status, equals(QrValidationStatus.expired));
    });

    test('Slightly expired payload passes due to tolerance', () {
      // Expired 1 second ago
      final base64Payload = createValidPayload(
        issuedAt: currentTime - 5000,
        expiresAt: currentTime - 1000,
      );
      
      // Tolerance is 2 seconds, so 1 second late is okay
      final result = validator.validate(base64Payload, currentTimeMs: currentTime);
      
      expect(result.isValid, isTrue);
      expect(result.status, equals(QrValidationStatus.valid));
    });

    test('Modified payload fails signature validation', () {
      final payload = QrPayload(
        sessionId: 'session-123',
        challenge: 'nonce',
        issuedAt: currentTime,
        expiresAt: currentTime + 5000,
        host: '192.168.1.2', // Changed IP without regenerating signature
        port: 8080,
        sessionToken: 'secret-token',
        signature: 'valid-signature-for-old-data',
      );
      
      final result = validator.validate(payload.toBase64EncodedString(), currentTimeMs: currentTime);
      
      expect(result.isValid, isFalse);
      expect(result.status, equals(QrValidationStatus.invalidSignature));
    });

    test('Malformed payload string fails gracefully', () {
      // Not base64
      final result1 = validator.validate('not-a-valid-payload');
      expect(result1.status, equals(QrValidationStatus.malformed));

      // Valid base64 but bad JSON
      final badJson = base64Url.encode(utf8.encode('{ bad json }'));
      final result2 = validator.validate(badJson);
      expect(result2.status, equals(QrValidationStatus.malformed));
    });
  });
}
