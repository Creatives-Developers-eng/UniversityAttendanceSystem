export 'local_attendance_response.dart';

/// Official attendance submission request payload sent from Student client to Delegate Local Server
/// according to LOCAL_SERVER_PROTOCOL.md section 1.10
class LocalAttendanceRequest {
  final String requestId;
  final String sessionId;
  final String studentId;
  final String deviceIdentifier;
  final String nonce;
  final int timestamp;
  final String attendanceMethod; // 'QR' | 'Biometric'
  final String? biometricHash;

  const LocalAttendanceRequest({
    required this.requestId,
    required this.sessionId,
    required this.studentId,
    required this.deviceIdentifier,
    required this.nonce,
    required this.timestamp,
    this.attendanceMethod = 'QR',
    this.biometricHash,
  });

  Map<String, dynamic> toJson() => {
        'request_id': requestId,
        'session_id': sessionId,
        'student_id': studentId,
        'device_identifier': deviceIdentifier,
        'nonce': nonce,
        'timestamp': timestamp,
        'attendance_method': attendanceMethod,
        if (biometricHash != null) 'biometric_hash': biometricHash,
      };

  factory LocalAttendanceRequest.fromJson(Map<String, dynamic> json) {
    return LocalAttendanceRequest(
      requestId: json['request_id'] as String,
      sessionId: json['session_id'] as String,
      studentId: json['student_id'] as String,
      deviceIdentifier: json['device_identifier'] as String,
      nonce: json['nonce'] as String,
      timestamp: json['timestamp'] as int,
      attendanceMethod: json['attendance_method'] as String? ?? 'QR',
      biometricHash: json['biometric_hash'] as String?,
    );
  }
}
