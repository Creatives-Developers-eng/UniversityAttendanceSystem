import '../../local_server/models/local_attendance_request.dart';

/// Immutable record stored in the idempotency cache
class IdempotencyRecord {
  final String requestId;
  final String studentId;
  final String sessionId;
  final String nonce;
  final DateTime recordedAt;
  final LocalAttendanceResponse cachedResponse;

  const IdempotencyRecord({
    required this.requestId,
    required this.studentId,
    required this.sessionId,
    required this.nonce,
    required this.recordedAt,
    required this.cachedResponse,
  });
}

/// In-memory cache for idempotency tracking, duplicate attendance prevention,
/// and consumed nonce verification on the delegate local server.
class IdempotencyCache {
  final int maxCapacity;

  // Key: requestId -> IdempotencyRecord
  final Map<String, IdempotencyRecord> _requests = {};

  // Key: "$sessionId:$studentId" -> true
  final Set<String> _attendedStudents = {};

  // Key: nonce -> recordedAt
  final Map<String, DateTime> _consumedNonces = {};

  IdempotencyCache({this.maxCapacity = 1000});

  /// Total number of unique attendance submissions cached
  int get totalRecordedRequests => _requests.length;

  /// Total number of unique students who have attended across active sessions
  int get totalStudentsAttended => _attendedStudents.length;

  /// Checks if a request with this [requestId] has already been processed
  bool hasRequestId(String requestId) {
    return _requests.containsKey(requestId);
  }

  /// Retrieves the cached response for an existing [requestId] if present
  LocalAttendanceResponse? getCachedResponse(String requestId) {
    return _requests[requestId]?.cachedResponse;
  }

  /// Checks if a student has already recorded attendance in the given session
  bool hasStudentAttended({
    required String studentId,
    required String sessionId,
  }) {
    final key = _makeStudentSessionKey(studentId, sessionId);
    return _attendedStudents.contains(key);
  }

  /// Checks if a dynamic QR nonce has already been consumed
  bool isNonceConsumed(String nonce) {
    return _consumedNonces.containsKey(nonce);
  }

  /// Marks a dynamic QR nonce as consumed to prevent replay attacks
  void markNonceConsumed(String nonce) {
    _consumedNonces[nonce] = DateTime.now();
  }

  /// Records a successful attendance transaction into the idempotency cache
  void recordSuccess({
    required String requestId,
    required String studentId,
    required String sessionId,
    required String nonce,
    required LocalAttendanceResponse response,
  }) {
    if (_requests.length >= maxCapacity) {
      _evictOldest();
    }

    final record = IdempotencyRecord(
      requestId: requestId,
      studentId: studentId,
      sessionId: sessionId,
      nonce: nonce,
      recordedAt: DateTime.now(),
      cachedResponse: response,
    );

    _requests[requestId] = record;
    _attendedStudents.add(_makeStudentSessionKey(studentId, sessionId));
    _consumedNonces[nonce] = DateTime.now();
  }

  /// Clears cache entries for a specific session upon session closure
  void clearSession(String sessionId) {
    _requests.removeWhere((k, v) => v.sessionId == sessionId);
    _attendedStudents.removeWhere((k) => k.endsWith(':$sessionId'));
  }

  /// Clears all idempotency and duplicate tracking records
  void clearAll() {
    _requests.clear;
    _requests.clear();
    _attendedStudents.clear();
    _consumedNonces.clear();
  }

  void _evictOldest() {
    if (_requests.isNotEmpty) {
      final oldestKey = _requests.keys.first;
      _requests.remove(oldestKey);
    }
  }

  String _makeStudentSessionKey(String studentId, String sessionId) {
    return '$studentId:$sessionId';
  }
}
