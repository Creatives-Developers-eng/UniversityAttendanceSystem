import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'qr_payload.dart';

/// Generates a dynamic QR payload that updates periodically.
class DynamicQrGenerator {
  Timer? _timer;
  final _qrStreamController = StreamController<String>.broadcast();
  final _random = Random.secure();

  /// Stream of Base64 URL-safe encoded QR payloads.
  Stream<String> get qrStream => _qrStreamController.stream;

  /// Starts the periodic generation of the dynamic QR payload.
  /// Refreshes every [refreshInterval] (defaults to 5 seconds).
  void startGeneration({
    required String sessionId,
    required String host,
    required int port,
    required String sessionToken,
    Duration refreshInterval = const Duration(seconds: 5),
  }) {
    // Generate immediately on start
    _generateAndEmit(sessionId, host, port, sessionToken, refreshInterval);

    // Then periodically
    _timer = Timer.periodic(refreshInterval, (_) {
      _generateAndEmit(sessionId, host, port, sessionToken, refreshInterval);
    });
  }

  void _generateAndEmit(String sessionId, String host, int port, String sessionToken, Duration validDuration) {
    if (_qrStreamController.isClosed) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final expiresAt = now + validDuration.inMilliseconds;
    
    final challengeString = _generateNonce();

    final signature = QrPayload.generateSignature(
      sessionId: sessionId,
      challenge: challengeString,
      issuedAt: now,
      expiresAt: expiresAt,
      host: host,
      port: port,
      sessionToken: sessionToken,
    );

    final payload = QrPayload(
      sessionId: sessionId,
      challenge: challengeString,
      issuedAt: now,
      expiresAt: expiresAt,
      host: host,
      port: port,
      sessionToken: sessionToken,
      signature: signature,
    );

    _qrStreamController.add(payload.toBase64EncodedString());
  }

  String _generateNonce() {
    final values = List<int>.generate(16, (i) => _random.nextInt(256));
    // Remove padding to keep the nonce visually clean if needed
    return base64Url.encode(values).replaceAll('=', '');
  }

  /// Stops generation and closes the stream.
  void stop() {
    _timer?.cancel();
    _timer = null;
    if (!_qrStreamController.isClosed) {
      _qrStreamController.close();
    }
  }
}
