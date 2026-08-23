import '../generator/qr_payload.dart';

enum QrValidationStatus {
  valid,
  expired,
  invalidSignature,
  malformed,
}

class QrValidationResult {
  final QrValidationStatus status;
  final String message;
  final QrPayload? payload;

  QrValidationResult._(this.status, this.message, [this.payload]);

  factory QrValidationResult.valid(QrPayload payload) => 
      QrValidationResult._(QrValidationStatus.valid, 'QR code is valid.', payload);

  factory QrValidationResult.expired() => 
      QrValidationResult._(QrValidationStatus.expired, 'QR code has expired.');

  factory QrValidationResult.invalidSignature() => 
      QrValidationResult._(QrValidationStatus.invalidSignature, 'QR code signature is invalid.');

  factory QrValidationResult.malformed() => 
      QrValidationResult._(QrValidationStatus.malformed, 'QR code data is malformed.');

  bool get isValid => status == QrValidationStatus.valid;
}
