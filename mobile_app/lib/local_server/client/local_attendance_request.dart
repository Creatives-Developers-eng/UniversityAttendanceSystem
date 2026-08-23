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
}
