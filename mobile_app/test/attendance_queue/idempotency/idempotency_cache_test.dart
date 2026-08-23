import 'package:flutter_test/flutter_test.dart';
import '../../../lib/attendance_queue/idempotency/idempotency_record.dart';
import '../../../lib/attendance_queue/idempotency/idempotency_cache.dart';

void main() {
  group('IdempotencyCache Tests', () {
    late IdempotencyCache cache;

    setUp(() {
      cache = IdempotencyCache();
    });

    test('getCachedResult returns null for unseen request', () {
      expect(cache.getCachedResult('req1'), isNull);
    });

    test('cacheResult stores the request and can retrieve it', () {
      final record = IdempotencyRecord(isSuccess: true, timestamp: 12345);
      cache.cacheResult(
        requestId: 'req1', 
        studentId: 'stu1', 
        nonce: 'nonce1', 
        record: record,
      );

      final cached = cache.getCachedResult('req1');
      expect(cached, isNotNull);
      expect(cached?.isSuccess, isTrue);
      expect(cached?.timestamp, 12345);
    });

    test('hasStudentAttended returns true only on successful requests', () {
      // Failed request should not mark student as attended
      cache.cacheResult(
        requestId: 'req1', 
        studentId: 'stu1', 
        nonce: 'nonce1', 
        record: IdempotencyRecord(isSuccess: false, timestamp: 1, errorCode: 'ERR'),
      );
      
      expect(cache.hasStudentAttended('stu1'), isFalse);

      // Successful request marks student as attended
      cache.cacheResult(
        requestId: 'req2', 
        studentId: 'stu1', 
        nonce: 'nonce2', 
        record: IdempotencyRecord(isSuccess: true, timestamp: 2),
      );

      expect(cache.hasStudentAttended('stu1'), isTrue);
    });

    test('isNonceUsed returns true regardless of request success', () {
      cache.cacheResult(
        requestId: 'req1', 
        studentId: 'stu1', 
        nonce: 'nonce_failed', 
        record: IdempotencyRecord(isSuccess: false, timestamp: 1),
      );

      cache.cacheResult(
        requestId: 'req2', 
        studentId: 'stu2', 
        nonce: 'nonce_success', 
        record: IdempotencyRecord(isSuccess: true, timestamp: 2),
      );

      expect(cache.isNonceUsed('nonce_failed'), isTrue);
      expect(cache.isNonceUsed('nonce_success'), isTrue);
      expect(cache.isNonceUsed('nonce_unused'), isFalse);
    });

    test('clear wipes all data', () {
      cache.cacheResult(
        requestId: 'req1', 
        studentId: 'stu1', 
        nonce: 'nonce1', 
        record: IdempotencyRecord(isSuccess: true, timestamp: 1),
      );

      cache.clear();

      expect(cache.getCachedResult('req1'), isNull);
      expect(cache.hasStudentAttended('stu1'), isFalse);
      expect(cache.isNonceUsed('nonce1'), isFalse);
    });
  });
}
