class LocalAttendanceRequest {
  final String requestId;
  final String sessionId;
  final String studentId;
  final String deviceIdentifier;
  final String nonce;
  final int timestamp;
  final String attendanceMethod;
  final String? biometricHash;

  LocalAttendanceRequest({
    required this.requestId,
    required this.sessionId,
    required this.studentId,
    required this.deviceIdentifier,
    required this.nonce,
    required this.timestamp,
    this.attendanceMethod = 'QR',
    this.biometricHash,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'request_id': requestId,
      'session_id': sessionId,
      'student_id': studentId,
      'device_identifier': deviceIdentifier,
      'nonce': nonce,
      'timestamp': timestamp,
      'attendance_method': attendanceMethod,
    };
    
    if (biometricHash != null) {
      map['biometric_hash'] = biometricHash as Object;
    }
    
    return map;
  }

  factory LocalAttendanceRequest.fromMap(Map<String, dynamic> map) {
    return LocalAttendanceRequest(
      requestId: map['request_id'] as String,
      sessionId: map['session_id'] as String,
      studentId: map['student_id'] as String,
      deviceIdentifier: map['device_identifier'] as String,
      nonce: map['nonce'] as String,
      timestamp: map['timestamp'] as int,
      attendanceMethod: map['attendance_method'] as String? ?? 'QR',
      biometricHash: map['biometric_hash'] as String?,
    );
  }
}
