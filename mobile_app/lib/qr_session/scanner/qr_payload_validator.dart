import '../generator/qr_payload.dart';
import 'qr_validation_result.dart';

class QrPayloadValidator {
  /// Tolerance in milliseconds to account for slight clock drifts between devices.
  static const int timeToleranceMs = 2000; 

  /// Validates a Base64 encoded QR payload string.
  /// [currentTimeMs] is optional, used for deterministic testing.
  QrValidationResult validate(String base64Payload, {int? currentTimeMs}) {
    try {
      final payload = QrPayload.fromBase64EncodedString(base64Payload);
      
      // 1. Verify Signature
      final expectedSignature = QrPayload.generateSignature(
        sessionId: payload.sessionId,
        challenge: payload.challenge,
        issuedAt: payload.issuedAt,
        expiresAt: payload.expiresAt,
        host: payload.host,
        port: payload.port,
        sessionToken: payload.sessionToken,
      );

      if (payload.signature != expectedSignature) {
        return QrValidationResult.invalidSignature();
      }

      // 2. Verify Time Window
      final now = currentTimeMs ?? DateTime.now().millisecondsSinceEpoch;

      if (now > (payload.expiresAt + timeToleranceMs)) {
        return QrValidationResult.expired();
      }

      // QR is valid
      return QrValidationResult.valid(payload);
    } catch (e) {
      // JSON decoding, Base64 decoding, or parsing failed
      return QrValidationResult.malformed();
    }
  }
}
