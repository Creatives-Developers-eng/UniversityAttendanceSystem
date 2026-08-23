import 'idempotency_record.dart';

class IdempotencyCache {
  // Store by request_id for exact replay (Idempotency)
  final Map<String, IdempotencyRecord> _requests = {};
  
  // Store by student_id to prevent double attendance in the same session
  final Set<String> _attendedStudents = {};
  
  // Store by nonce to prevent replay attacks
  final Set<String> _usedNonces = {};

  /// Checks if a request has been processed before.
  /// If it has, returns the exact same result (Idempotency).
  IdempotencyRecord? getCachedResult(String requestId) {
    return _requests[requestId];
  }

  /// Checks if the student has already successfully attended.
  bool hasStudentAttended(String studentId) {
    return _attendedStudents.contains(studentId);
  }

  /// Checks if the nonce was already used in this session.
  bool isNonceUsed(String nonce) {
    return _usedNonces.contains(nonce);
  }

  /// Caches the result of a processed request.
  void cacheResult({
    required String requestId,
    required String studentId,
    required String nonce,
    required IdempotencyRecord record,
  }) {
    _requests[requestId] = record;
    
    // Always consume the nonce, even if the request failed, to prevent 
    // attackers from repeatedly guessing/re-trying a valid nonce with different parameters.
    _usedNonces.add(nonce);
    
    // Only mark student as attended if it was a successful request.
    if (record.isSuccess) {
      _attendedStudents.add(studentId);
    }
  }

  /// Clears the cache. Useful when a new session starts.
  void clear() {
    _requests.clear();
    _attendedStudents.clear();
    _usedNonces.clear();
  }
}
