import 'dart:convert';
import 'dart:typed_data';

/// Immutable model representing the local network service beacon payload
/// broadcasted by the delegate server over UDP.
class ServiceBeacon {
  static const String defaultServiceName = 'UAS_ATTENDANCE_SERVER';

  final String serviceName;
  final String sessionId;
  final String serverIp;
  final int port;
  final String mode; // 'dynamic_qr' | 'direct_biometric'
  final int timestamp;
  final String? signature;

  const ServiceBeacon({
    this.serviceName = defaultServiceName,
    required this.sessionId,
    required this.serverIp,
    required this.port,
    this.mode = 'dynamic_qr',
    required this.timestamp,
    this.signature,
  });

  /// Base URL constructed from beacon IP and Port
  String get baseUrl => 'http://$serverIp:$port';

  Map<String, dynamic> toJson() => {
        'service': serviceName,
        'session_id': sessionId,
        'ip': serverIp,
        'port': port,
        'mode': mode,
        'timestamp': timestamp,
        if (signature != null) 'sig': signature,
      };

  factory ServiceBeacon.fromJson(Map<String, dynamic> json) {
    return ServiceBeacon(
      serviceName: json['service'] as String? ?? defaultServiceName,
      sessionId: json['session_id'] as String,
      serverIp: json['ip'] as String,
      port: json['port'] as int,
      mode: json['mode'] as String? ?? 'dynamic_qr',
      timestamp: json['timestamp'] as int,
      signature: json['sig'] as String?,
    );
  }

  Uint8List toDatagramBytes() {
    final jsonString = jsonEncode(toJson());
    return Uint8List.fromList(utf8.encode(jsonString));
  }

  static ServiceBeacon? fromDatagramBytes(List<int> bytes) {
    try {
      final jsonString = utf8.decode(bytes);
      final json = jsonDecode(jsonString);
      if (json is Map<String, dynamic>) {
        return ServiceBeacon.fromJson(json);
      }
    } catch (_) {}
    return null;
  }

  @override
  String toString() =>
      'ServiceBeacon($serviceName, session: $sessionId, endpoint: $serverIp:$port, mode: $mode)';
}
