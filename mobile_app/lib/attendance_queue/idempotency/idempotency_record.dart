class IdempotencyRecord {
  final bool isSuccess;
  final String? errorCode;
  final String? message;
  final int timestamp;

  IdempotencyRecord({
    required this.isSuccess,
    this.errorCode,
    this.message,
    required this.timestamp,
  });
}
