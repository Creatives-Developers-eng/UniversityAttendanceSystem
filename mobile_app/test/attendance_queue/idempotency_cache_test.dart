import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/idempotency/idempotency_cache.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';

void main() {
  group('Task 11: Idempotency Cache & Duplicate Prevention Tests', () {
    late IdempotencyCache cache;

    setUp(() {
      cache = IdempotencyCache(maxCapacity: 5);
    });

    test('Records successful transaction and returns identical cached response on re-query', () {
      const response = LocalAttendanceResponse(
        status: 'SUCCESS',
        requestId: 'req-unique-101',
        requestState: 'Accepted',
        timestamp: 1770854400000,
        confirmationSignature: 'hmac-proof-sig',
      );

      expect(cache.hasRequestId('req-unique-101'), isFalse);
      expect(cache.getCachedResponse('req-unique-101'), isNull);

      cache.recordSuccess(
        requestId: 'req-unique-101',
        studentId: 'student-444',
        sessionId: 'session-555',
        nonce: 'nonce-777',
        response: response,
      );

      expect(cache.hasRequestId('req-unique-101'), isTrue);
      final cached = cache.getCachedResponse('req-unique-101');
      expect(cached, isNotNull);
      expect(cached!.status, 'SUCCESS');
      expect(cached.confirmationSignature, 'hmac-proof-sig');
    });

    test('Prevents duplicate student attendance in the same session', () {
      const response = LocalAttendanceResponse(
        status: 'SUCCESS',
        requestId: 'req-1',
        requestState: 'Accepted',
        timestamp: 1770854400000,
      );

      cache.recordSuccess(
        requestId: 'req-1',
        studentId: 'student-A',
        sessionId: 'session-1',
        nonce: 'nonce-1',
        response: response,
      );

      // Student-A in Session-1 has attended
      expect(cache.hasStudentAttended(studentId: 'student-A', sessionId: 'session-1'), isTrue);

      // Student-B in Session-1 has NOT attended
      expect(cache.hasStudentAttended(studentId: 'student-B', sessionId: 'session-1'), isFalse);

      // Student-A in Session-2 has NOT attended
      expect(cache.hasStudentAttended(studentId: 'student-A', sessionId: 'session-2'), isFalse);
    });

    test('Prevents nonce reuse (Anti-Replay Attack)', () {
      expect(cache.isNonceConsumed('nonce-fresh-1'), isFalse);

      cache.markNonceConsumed('nonce-fresh-1');
      expect(cache.isNonceConsumed('nonce-fresh-1'), isTrue);
    });

    test('Evicts oldest record when reaching capacity limit', () {
      for (int i = 1; i <= 5; i++) {
        cache.recordSuccess(
          requestId: 'req-$i',
          studentId: 'student-$i',
          sessionId: 'session-cap',
          nonce: 'nonce-$i',
          response: LocalAttendanceResponse(
            status: 'SUCCESS',
            requestId: 'req-$i',
            requestState: 'Accepted',
            timestamp: 1770854400000 + i,
          ),
        );
      }

      expect(cache.totalRecordedRequests, 5);
      expect(cache.hasRequestId('req-1'), isTrue);

      // Add 6th item to trigger eviction of req-1
      cache.recordSuccess(
        requestId: 'req-6',
        studentId: 'student-6',
        sessionId: 'session-cap',
        nonce: 'nonce-6',
        response: const LocalAttendanceResponse(
          status: 'SUCCESS',
          requestId: 'req-6',
          requestState: 'Accepted',
          timestamp: 1770854400006,
        ),
      );

      expect(cache.totalRecordedRequests, 5);
      expect(cache.hasRequestId('req-1'), isFalse); // req-1 evicted
      expect(cache.hasRequestId('req-6'), isTrue);
    });

    test('clearSession removes session-specific records', () {
      cache.recordSuccess(
        requestId: 'req-s1',
        studentId: 'std-1',
        sessionId: 'sess-to-clear',
        nonce: 'n-1',
        response: const LocalAttendanceResponse(
          status: 'SUCCESS',
          requestId: 'req-s1',
          requestState: 'Accepted',
          timestamp: 1770854400000,
        ),
      );

      cache.clearSession('sess-to-clear');
      expect(cache.hasRequestId('req-s1'), isFalse);
      expect(cache.hasStudentAttended(studentId: 'std-1', sessionId: 'sess-to-clear'), isFalse);
    });
  });
}
