import 'dart:async';
import 'qr_crypto.dart';
import 'qr_payload.dart';

/// Periodically generates dynamic, cryptographically signed QR payloads for classroom attendance
class DynamicQrGenerator {
  final String sessionId;
  final String serverIp;
  final int port;
  final String secretKey;
  final int ttlSeconds;
  final Duration refreshInterval;

  Timer? _timer;
  QrPayload? _currentPayload;
  final StreamController<QrPayload> _qrController =
      StreamController<QrPayload>.broadcast();

  DynamicQrGenerator({
    required this.sessionId,
    required this.serverIp,
    required this.port,
    required this.secretKey,
    this.ttlSeconds = 15,
    this.refreshInterval = const Duration(seconds: 10),
  });

  /// The most recently generated QR payload
  QrPayload? get currentPayload => _currentPayload;

  /// Stream of rotating QR payloads
  Stream<QrPayload> get qrStream => _qrController.stream;

  /// Whether the rotating generator is actively running
  bool get isGenerating => _timer != null && _timer!.isActive;

  /// Starts rotating the QR code periodically
  void start() {
    stop();

    // Emit initial payload immediately
    _currentPayload = generateImmediatePayload();
    if (!_qrController.isClosed) {
      _qrController.add(_currentPayload!);
    }

    _timer = Timer.periodic(refreshInterval, (_) {
      _currentPayload = generateImmediatePayload();
      if (!_qrController.isClosed) {
        _qrController.add(_currentPayload!);
      }
    });
  }

  /// Generates a single, fresh QrPayload with a unique cryptographic nonce and HMAC signature
  QrPayload generateImmediatePayload() {
    final nonce = QrCrypto.generateNonce(16);
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    final signable = '$sessionId|$serverIp|$port|$nonce|$timestamp|$ttlSeconds';
    final signature = QrCrypto.computeHmacSha256(secretKey, signable);

    return QrPayload(
      sessionId: sessionId,
      serverIp: serverIp,
      port: port,
      nonce: nonce,
      timestamp: timestamp,
      ttlSeconds: ttlSeconds,
      signature: signature,
    );
  }

  /// Verifies the cryptographic integrity, authenticity, and freshness of a received QR payload
  bool verifyPayload(
    QrPayload payload, {
    int? currentTimestampMs,
    int toleranceSeconds = 30,
  }) {
    // 1. Session ID Match
    if (payload.sessionId != sessionId) {
      return false;
    }

    // 2. Cryptographic HMAC Signature Verification
    final signable = payload.signableContent;
    final isValidSignature = QrCrypto.verifyHmacSha256(
      secretKey,
      signable,
      payload.signature,
    );
    if (!isValidSignature) {
      return false;
    }

    // 3. Expiration Check with tolerance
    final now = currentTimestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final maxAllowedTime = payload.timestamp + (toleranceSeconds * 1000);
    final minAllowedTime = payload.timestamp - (toleranceSeconds * 1000);

    if (now > maxAllowedTime || now < minAllowedTime) {
      return false;
    }

    return true;
  }

  /// Stops periodic generation
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Disposes the generator and closes streams
  void dispose() {
    stop();
    if (!_qrController.isClosed) {
      _qrController.close();
    }
  }
}
