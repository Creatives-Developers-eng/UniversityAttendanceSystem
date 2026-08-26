import 'dart:convert';

/// Encapsulates the immutable payload embedded inside the dynamic QR code
class QrPayload {
  final String sessionId;
  final String serverIp;
  final int port;
  final String nonce;
  final int timestamp;
  final int ttlSeconds;
  final String signature;

  const QrPayload({
    required this.sessionId,
    required this.serverIp,
    required this.port,
    required this.nonce,
    required this.timestamp,
    this.ttlSeconds = 15,
    required this.signature,
  });

  /// The raw payload string to sign/verify
  String get signableContent => '$sessionId|$serverIp|$port|$nonce|$timestamp|$ttlSeconds';

  /// Whether this payload has exceeded its time-to-live
  bool isExpired([int? currentTimestampMs]) {
    final now = currentTimestampMs ?? DateTime.now().millisecondsSinceEpoch;
    final expirationTime = timestamp + (ttlSeconds * 1000);
    return now > expirationTime;
  }

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'ip': serverIp,
        'port': port,
        'nonce': nonce,
        'ts': timestamp,
        'ttl': ttlSeconds,
        'sig': signature,
      };

  factory QrPayload.fromJson(Map<String, dynamic> json) {
    return QrPayload(
      sessionId: json['session_id'] as String,
      serverIp: json['ip'] as String,
      port: json['port'] as int,
      nonce: json['nonce'] as String,
      timestamp: json['ts'] as int,
      ttlSeconds: json['ttl'] as int? ?? 15,
      signature: json['sig'] as String,
    );
  }

  /// Encodes this payload to a compact base64-encoded string for QR display
  String toEncodedString() {
    final jsonStr = jsonEncode(toJson());
    return base64Url.encode(utf8.encode(jsonStr));
  }

  /// Parses a compact encoded QR string back to a QrPayload
  static QrPayload? fromEncodedString(String encoded) {
    try {
      final jsonStr = utf8.decode(base64Url.decode(encoded));
      final json = jsonDecode(jsonStr);
      if (json is Map<String, dynamic>) {
        return QrPayload.fromJson(json);
      }
    } catch (_) {}
    return null;
  }

  @override
  String toString() =>
      'QrPayload(session: $sessionId, endpoint: $serverIp:$port, nonce: $nonce, ts: $timestamp)';
}
