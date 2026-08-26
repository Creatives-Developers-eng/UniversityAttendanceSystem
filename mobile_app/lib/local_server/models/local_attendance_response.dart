/// Standard response status values for local attendance protocol
enum LocalResponseStatus {
  success,
  rejected,
}

/// Standardized error codes according to LOCAL_SERVER_PROTOCOL.md
class LocalAttendanceErrorCode {
  static const String duplicateAttendance = 'DUPLICATE_ATTENDANCE';
  static const String invalidNonce = 'INVALID_NONCE';
  static const String staleTimestamp = 'STALE_TIMESTAMP';
  static const String sessionExpired = 'SESSION_EXPIRED';
  static const String sessionNotActive = 'SESSION_NOT_ACTIVE';
  static const String sessionMismatch = 'SESSION_MISMATCH';
  static const String studentNotEnrolled = 'STUDENT_NOT_ENROLLED';
  static const String deviceMismatch = 'DEVICE_MISMATCH';
  static const String unauthorizedSessionToken = 'UNAUTHORIZED_SESSION_TOKEN';
  static const String missingBiometricData = 'MISSING_BIOMETRIC_DATA';
  static const String queueFull = 'QUEUE_FULL';
  static const String internalError = 'INTERNAL_ERROR';
}

/// Official local attendance response returned from Delegate Local Server to Student
/// conforming to LOCAL_SERVER_PROTOCOL.md section 1.12
class LocalAttendanceResponse {
  final String status; // 'SUCCESS' | 'REJECTED'
  final String requestId;
  final String requestState; // 'Accepted' | 'Rejected'
  final int timestamp;
  final String? confirmationSignature;
  final String? errorCode;
  final String? message;

  const LocalAttendanceResponse({
    required this.status,
    required this.requestId,
    required this.requestState,
    required this.timestamp,
    this.confirmationSignature,
    this.errorCode,
    this.message,
  });

  /// Factory for accepted attendance
  factory LocalAttendanceResponse.accepted({
    required String requestId,
    required String confirmationSignature,
    int? timestamp,
    String message = 'Attendance successfully recorded',
  }) {
    return LocalAttendanceResponse(
      status: 'SUCCESS',
      requestId: requestId,
      requestState: 'Accepted',
      timestamp: timestamp ?? DateTime.now().millisecondsSinceEpoch,
      confirmationSignature: confirmationSignature,
      message: message,
    );
  }

  /// Factory for rejected attendance
  factory LocalAttendanceResponse.rejected({
    required String requestId,
    required String errorCode,
    required String message,
    int? timestamp,
  }) {
    return LocalAttendanceResponse(
      status: 'REJECTED',
      requestId: requestId,
      requestState: 'Rejected',
      timestamp: timestamp ?? DateTime.now().millisecondsSinceEpoch,
      errorCode: errorCode,
      message: message,
    );
  }

  /// Factory for duplicate attendance rejection
  factory LocalAttendanceResponse.duplicate({
    required String requestId,
    String message = 'Student has already recorded attendance in this session',
  }) {
    return LocalAttendanceResponse.rejected(
      requestId: requestId,
      errorCode: LocalAttendanceErrorCode.duplicateAttendance,
      message: message,
    );
  }

  /// Factory for stale timestamp rejection
  factory LocalAttendanceResponse.stale({
    required String requestId,
    required int deltaMs,
  }) {
    return LocalAttendanceResponse.rejected(
      requestId: requestId,
      errorCode: LocalAttendanceErrorCode.staleTimestamp,
      message: 'Request timestamp is stale (delta: ${deltaMs}ms > 30s)',
    );
  }

  /// Factory for expired session rejection
  factory LocalAttendanceResponse.sessionExpired({
    required String requestId,
    String message = 'The attendance session has expired',
  }) {
    return LocalAttendanceResponse.rejected(
      requestId: requestId,
      errorCode: LocalAttendanceErrorCode.sessionExpired,
      message: message,
    );
  }

  /// Whether the response indicates an accepted attendance
  bool get isSuccess => status == 'SUCCESS' && requestState == 'Accepted';

  Map<String, dynamic> toJson() => {
        'status': status,
        'request_id': requestId,
        'request_state': requestState,
        'timestamp': timestamp,
        if (confirmationSignature != null) 'confirmation_signature': confirmationSignature,
        if (errorCode != null) 'error_code': errorCode,
        if (message != null) 'message': message,
      };

  factory LocalAttendanceResponse.fromJson(Map<String, dynamic> json) {
    return LocalAttendanceResponse(
      status: json['status'] as String? ?? 'REJECTED',
      requestId: json['request_id'] as String? ?? '',
      requestState: json['request_state'] as String? ?? 'Rejected',
      timestamp: json['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      confirmationSignature: json['confirmation_signature'] as String?,
      errorCode: json['error_code'] as String?,
      message: json['message'] as String?,
    );
  }

  @override
  String toString() =>
      'LocalAttendanceResponse($status, state: $requestState, req: $requestId, code: $errorCode)';
}
