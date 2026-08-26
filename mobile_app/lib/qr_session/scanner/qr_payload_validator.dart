import '../generator/qr_crypto.dart';
import '../generator/qr_payload.dart';

/// Result of scanning and validating a raw dynamic QR payload on the student client device
class QrValidationResult {
  final bool isValid;
  final QrPayload? payload;
  final String? errorCode;
  final String? errorMessage;

  const QrValidationResult.success(this.payload)
      : isValid = true,
        errorCode = null,
        errorMessage = null;

  const QrValidationResult.failure({
    required this.errorCode,
    required this.errorMessage,
    this.payload,
  }) : isValid = false;

  @override
  String toString() => isValid
      ? 'QrValidationResult.success(session: ${payload?.sessionId})'
      : 'QrValidationResult.failure($errorCode: $errorMessage)';
}

/// Client-side validator for scanned QR codes before submitting attendance to local server
class QrPayloadValidator {
  final int maxTimeSkewToleranceMs;

  const QrPayloadValidator({
    this.maxTimeSkewToleranceMs = 25000, // 25 seconds sliding window
  });

  /// Validates a raw string captured from the camera QR scanner
  QrValidationResult validateRawQr(
    String rawQrContent, {
    String? expectedSessionId,
    String? secretKey,
    int? currentTimestampMs,
  }) {
    if (rawQrContent.trim().isEmpty) {
      return const QrValidationResult.failure(
        errorCode: 'EMPTY_QR_CONTENT',
        errorMessage: 'Scanned QR code is empty',
      );
    }

    final payload = QrPayload.fromEncodedString(rawQrContent.trim());
    if (payload == null) {
      return const QrValidationResult.failure(
        errorCode: 'INVALID_QR_FORMAT',
        errorMessage: 'Unable to decode or parse QR payload structure',
      );
    }

    return validatePayload(
      payload,
      expectedSessionId: expectedSessionId,
      secretKey: secretKey,
      currentTimestampMs: currentTimestampMs,
    );
  }

  /// Validates a decoded QrPayload against time windows, session ID, IP format, and HMAC signature
  QrValidationResult validatePayload(
    QrPayload payload, {
    String? expectedSessionId,
    String? secretKey,
    int? currentTimestampMs,
  }) {
    // 1. Validate Session ID if provided
    if (expectedSessionId != null && payload.sessionId != expectedSessionId) {
      return QrValidationResult.failure(
        errorCode: 'SESSION_ID_MISMATCH',
        errorMessage: 'QR belongs to a different session (${payload.sessionId})',
        payload: payload,
      );
    }

    // 2. Validate IP and Port format
    if (!_isValidIpv4(payload.serverIp) || payload.port < 1024 || payload.port > 65535) {
      return QrValidationResult.failure(
        errorCode: 'INVALID_NETWORK_ENDPOINT',
        errorMessage: 'Invalid server endpoint in QR (${payload.serverIp}:${payload.port})',
        payload: payload,
      );
    }

    // 3. Validate Nonce presence
    if (payload.nonce.trim().isEmpty || payload.nonce.length < 16) {
      return QrValidationResult.failure(
        errorCode: 'INVALID_NONCE',
        errorMessage: 'Cryptographic nonce is missing or too short',
        payload: payload,
      );
    }

    // 4. Validate Time Window / Expiration
    final now = currentTimestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final delta = (now - payload.timestamp).abs();

    if (delta > maxTimeSkewToleranceMs) {
      return QrValidationResult.failure(
        errorCode: 'EXPIRED_QR_CODE',
        errorMessage: 'QR code has expired (time delta: ${delta}ms > max: ${maxTimeSkewToleranceMs}ms)',
        payload: payload,
      );
    }

    // 5. Validate HMAC Signature if secret key is supplied
    if (secretKey != null) {
      final isSignatureValid = QrCrypto.verifyHmacSha256(
        secretKey,
        payload.signableContent,
        payload.signature,
      );
      if (!isSignatureValid) {
        return QrValidationResult.failure(
          errorCode: 'INVALID_QR_SIGNATURE',
          errorMessage: 'QR cryptographic signature verification failed',
          payload: payload,
        );
      }
    }

    return QrValidationResult.success(payload);
  }

  static bool _isValidIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    for (final part in parts) {
      final intVal = int.tryParse(part);
      if (intVal == null || intVal < 0 || intVal > 255) return false;
    }
    return true;
  }
}
