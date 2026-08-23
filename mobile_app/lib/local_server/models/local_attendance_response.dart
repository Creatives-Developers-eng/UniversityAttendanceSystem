enum ResponseStatus {
  SUCCESS,
  REJECTED,
}

enum ErrorCode {
  DUPLICATE_ATTENDANCE,
  INVALID_NONCE,
  STALE_TIMESTAMP,
  SESSION_EXPIRED,
  UNAUTHORIZED_DEVICE,
  UNAUTHORIZED_SIGNATURE,
  INTERNAL_ERROR,
}

class LocalAttendanceResponse {
  final ResponseStatus status;
  final String requestId;
  final String requestState;
  final int timestamp;
  
  // Optional for successful responses
  final String? confirmationSignature;
  
  // Optional for rejected responses
  final ErrorCode? errorCode;

  LocalAttendanceResponse._({
    required this.status,
    required this.requestId,
    required this.requestState,
    required this.timestamp,
    this.confirmationSignature,
    this.errorCode,
  });

  /// Factory for creating a successful response.
  factory LocalAttendanceResponse.success({
    required String requestId,
    required int timestamp,
    required String confirmationSignature,
  }) {
    return LocalAttendanceResponse._(
      status: ResponseStatus.SUCCESS,
      requestId: requestId,
      requestState: 'Accepted',
      timestamp: timestamp,
      confirmationSignature: confirmationSignature,
    );
  }

  /// Factory for creating a rejected response.
  factory LocalAttendanceResponse.error({
    required String requestId,
    required int timestamp,
    required ErrorCode errorCode,
  }) {
    return LocalAttendanceResponse._(
      status: ResponseStatus.REJECTED,
      requestId: requestId,
      requestState: 'Rejected',
      timestamp: timestamp,
      errorCode: errorCode,
    );
  }

  /// Converts the response to a JSON-compatible Map as specified in LOCAL_SERVER_PROTOCOL.md.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'status': status.name,
      'request_id': requestId,
      'request_state': requestState,
      'timestamp': timestamp,
    };

    if (status == ResponseStatus.SUCCESS && confirmationSignature != null) {
      map['confirmation_signature'] = confirmationSignature;
    } else if (status == ResponseStatus.REJECTED && errorCode != null) {
      map['error_code'] = errorCode!.name;
    }

    return map;
  }
}
