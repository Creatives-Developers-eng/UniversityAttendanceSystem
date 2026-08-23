import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/attendance_queue/attendance_queue.dart';
import '../../lib/attendance_queue/queue_worker.dart';
import '../../lib/attendance_queue/queue_item.dart';
import '../../lib/attendance_queue/idempotency/idempotency_cache.dart';
import '../../lib/attendance_queue/idempotency/idempotency_record.dart';
import '../../lib/local_server/client/local_attendance_request.dart';
import '../../lib/local_server/auth/local_request_authorizer.dart';
import '../../lib/local_server/auth/auth_result.dart';

// Integrated Mock Worker for Simulation
class IntegrationQueueWorker implements QueueWorker {
  final IdempotencyCache cache;
  final LocalRequestAuthorizer authorizer;

  IntegrationQueueWorker({
    required this.cache,
    required this.authorizer,
  });

  @override
  RequestValidator get validator => (req) async => true;

  @override
  Future<bool> process(LocalAttendanceRequest request) async {
    // 1. Idempotency Check (Duplicate Request)
    if (cache.getCachedResult(request.requestId) != null) {
      return false; // Rejected: Duplicate
    }

    // 2. Double Attendance Check
    if (cache.hasStudentAttended(request.studentId)) {
      return false; // Rejected: Already attended
    }

    // 3. Authorization Check
    // We expect the nonce to hold the signature in this simulation just for the test
    final signature = request.nonce.startsWith('bad_sig_') ? 'bad' : _generateSignature(request, 'test_secret');
    
    final authResult = await authorizer.authorize(request, signature);
    if (authResult.status != AuthStatus.authorized) {
      return false; // Rejected: Unauthorized
    }

    // 4. Processing Delay Simulation
    await Future.delayed(const Duration(milliseconds: 5));

    // 5. Success
    cache.cacheResult(
      requestId: request.requestId,
      studentId: request.studentId,
      nonce: request.nonce,
      record: IdempotencyRecord(isSuccess: true, timestamp: DateTime.now().millisecondsSinceEpoch),
    );

    return true; // Success
  }

  String _generateSignature(LocalAttendanceRequest request, String secretKey) {
    final payload = '${request.requestId}:${request.sessionId}:${request.studentId}:${request.deviceIdentifier}:${request.nonce}:${request.timestamp}';
    final hmac = Hmac(sha256, utf8.encode(secretKey));
    return hmac.convert(utf8.encode(payload)).toString();
  }
}

void main() {
  group('Stress 50 Clients Simulation Test', () {
    late AttendanceQueue queue;
    late IntegrationQueueWorker worker;
    late IdempotencyCache cache;
    late LocalRequestAuthorizer authorizer;

    setUp(() {
      cache = IdempotencyCache();
      authorizer = LocalRequestAuthorizer(
        secretKey: 'test_secret',
        getRegisteredDevice: (studentId) async {
          if (studentId.contains('hacker')) return 'hacker_device';
          return 'device_$studentId';
        }
      );
      worker = IntegrationQueueWorker(
        cache: cache,
        authorizer: authorizer,
      );
      queue = AttendanceQueue(worker);
    });

    LocalAttendanceRequest _createRequest(int index, {String? studentId, String? reqId, bool badSig = false}) {
      final id = studentId ?? 'student_$index';
      return LocalAttendanceRequest(
        requestId: reqId ?? 'req_$index',
        sessionId: 'session_1',
        studentId: id,
        deviceIdentifier: 'device_$id',
        nonce: badSig ? 'bad_sig_$index' : 'nonce_$index',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    }

    test('Scenario 1: 50 concurrent valid requests processed without crash and good latency', () async {
      final stopwatch = Stopwatch()..start();
      
      final futures = <Future<bool>>[];
      for (int i = 0; i < 50; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i);
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }

      final results = await Future.wait(futures);
      stopwatch.stop();

      final successes = results.where((r) => r == true).length;
      expect(successes, 50, reason: 'All 50 requests should succeed');
      expect(queue.length, 0);
      
      // With 5ms processing time per item * 50 = 250ms minimum.
      // 2 seconds is very generous and ensures it doesn't fail on slow CIs.
      expect(stopwatch.elapsedMilliseconds, lessThan(2000), reason: 'Latency is too high');
    });

    test('Scenario 2: 25 valid + 25 exact duplicates (Idempotency check)', () async {
      final futures = <Future<bool>>[];
      
      // Enqueue 25 valid
      for (int i = 0; i < 25; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i);
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }
      
      // Enqueue 25 exact duplicates
      for (int i = 0; i < 25; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i); // same request ID as above
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }

      final results = await Future.wait(futures);
      
      final successes = results.where((r) => r == true).length;
      final failures = results.where((r) => r == false).length;
      
      expect(successes, 25, reason: '25 valid requests should succeed');
      expect(failures, 25, reason: '25 duplicates should fail instantly');
    });

    test('Scenario 3: Mixed (valid, invalid signature, duplicates)', () async {
      final futures = <Future<bool>>[];
      
      // 10 valid
      for (int i = 0; i < 10; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i);
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }
      
      // 10 invalid signature (hacker)
      for (int i = 10; i < 20; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i, studentId: 'hacker_$i', badSig: true);
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }
      
      // 10 exact duplicates of first 10
      for (int i = 0; i < 10; i++) {
        final completer = Completer<bool>();
        final request = _createRequest(i);
        queue.enqueue(QueueItem(request: request, completer: completer));
        futures.add(completer.future);
      }

      final results = await Future.wait(futures);
      
      final successes = results.where((r) => r == true).length;
      final failures = results.where((r) => r == false).length;
      
      expect(successes, 10, reason: 'Only the first 10 valid requests should succeed');
      expect(failures, 20, reason: '10 hackers and 10 duplicates should fail');
    });
  });
}
