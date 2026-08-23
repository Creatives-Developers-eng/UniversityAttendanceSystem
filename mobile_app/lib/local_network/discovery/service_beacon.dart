import 'dart:convert';

/// Represents a discovery payload broadcasted by the local server.
class ServiceBeacon {
  final String sessionId;
  final String ip;
  final int port;
  final int timestamp;

  ServiceBeacon({
    required this.sessionId,
    required this.ip,
    required this.port,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'ip': ip,
      'port': port,
      'timestamp': timestamp,
    };
  }

  factory ServiceBeacon.fromMap(Map<String, dynamic> map) {
    return ServiceBeacon(
      sessionId: map['sessionId'] ?? '',
      ip: map['ip'] ?? '',
      port: map['port'] ?? 0,
      timestamp: map['timestamp'] ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory ServiceBeacon.fromJson(String source) => 
      ServiceBeacon.fromMap(json.decode(source));
}
