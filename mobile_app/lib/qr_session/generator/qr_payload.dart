import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Represents the payload embedded in the Dynamic QR Code.
class QrPayload {
  final String sessionId;
  final String challenge; // Nonce
  final int issuedAt;
  final int expiresAt;
  final String host;
  final int port;
  final String sessionToken;
  final String signature;

  QrPayload({
    required this.sessionId,
    required this.challenge,
    required this.issuedAt,
    required this.expiresAt,
    required this.host,
    required this.port,
    required this.sessionToken,
    required this.signature,
  });

  Map<String, dynamic> toMap() {
    return {
      'session_id': sessionId,
      'challenge': challenge,
      'issued_at': issuedAt,
      'expires_at': expiresAt,
      'host': host,
      'port': port,
      'session_token': sessionToken,
      'signature': signature,
    };
  }

  /// Converts the payload to a URL-Safe Base64 encoded string
  String toBase64EncodedString() {
    final jsonString = json.encode(toMap());
    return base64Url.encode(utf8.encode(jsonString));
  }

  factory QrPayload.fromMap(Map<String, dynamic> map) {
    return QrPayload(
      sessionId: map['session_id'] ?? '',
      challenge: map['challenge'] ?? '',
      issuedAt: map['issued_at'] ?? 0,
      expiresAt: map['expires_at'] ?? 0,
      host: map['host'] ?? '',
      port: map['port'] ?? 0,
      sessionToken: map['session_token'] ?? '',
      signature: map['signature'] ?? '',
    );
  }

  factory QrPayload.fromBase64EncodedString(String base64Str) {
    // Add base64 padding if needed
    String normalized = base64Str;
    final padding = normalized.length % 4;
    if (padding > 0) {
      normalized += '=' * (4 - padding);
    }
    final decodedJson = utf8.decode(base64Url.decode(normalized));
    return QrPayload.fromMap(json.decode(decodedJson));
  }

  /// Helper to generate HMAC-SHA256 signature for the payload using the [sessionToken] as key.
  static String generateSignature({
    required String sessionId,
    required String challenge,
    required int issuedAt,
    required int expiresAt,
    required String host,
    required int port,
    required String sessionToken,
  }) {
    // Construct a deterministic string to sign
    final dataToSign = '$sessionId|$challenge|$issuedAt|$expiresAt|$host|$port';
    final keyBytes = utf8.encode(sessionToken);
    final dataBytes = utf8.encode(dataToSign);

    final hmac = Hmac(sha256, keyBytes);
    final digest = hmac.convert(dataBytes);
    
    return base64Url.encode(digest.bytes);
  }
}
