import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../../lib/local_server/client/local_attendance_request.dart';
import '../../lib/attendance_queue/queue_item.dart';
import '../../lib/attendance_queue/queue_worker.dart';
import '../../lib/attendance_queue/attendance_queue.dart';

void main() {
  group('AttendanceQueue Tests', () {
    test('Queue processes items in FIFO order without overlapping', () async {
      final List<String> processedOrder = [];
      int activeWorkers = 0;
      bool hasOverlapped = false;

      final worker = QueueWorker(validator: (req) async {
        activeWorkers++;
        if (activeWorkers > 1) {
          hasOverlapped = true;
        }

        // Simulate some asynchronous processing time
        await Future.delayed(const Duration(milliseconds: 50));
        processedOrder.add(req.studentId);
        
        activeWorkers--;
        return true;
      });

      final queue = AttendanceQueue(worker);

      final c1 = Completer<bool>();
      final c2 = Completer<bool>();
      final c3 = Completer<bool>();

      // Burst of requests at exactly the same time
      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r1', sessionId: 's1', studentId: 'student1', 
          deviceIdentifier: 'd1', nonce: 'n1', timestamp: 1
        ),
        completer: c1,
      ));

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r2', sessionId: 's2', studentId: 'student2', 
          deviceIdentifier: 'd2', nonce: 'n2', timestamp: 2
        ),
        completer: c2,
      ));

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r3', sessionId: 's3', studentId: 'student3', 
          deviceIdentifier: 'd3', nonce: 'n3', timestamp: 3
        ),
        completer: c3,
      ));

      final results = await Future.wait([c1.future, c2.future, c3.future]);

      expect(results, [true, true, true]);
      expect(processedOrder, ['student1', 'student2', 'student3'], reason: 'Should maintain FIFO order');
      expect(hasOverlapped, isFalse, reason: 'Worker should only process one request at a time');
    });

    test('Queue continues processing even if the worker throws an error', () async {
      final worker = QueueWorker(validator: (req) async {
        if (req.studentId == 'error_student') {
          throw Exception('Validation crashed!');
        }
        return true;
      });

      final queue = AttendanceQueue(worker);

      final c1 = Completer<bool>();
      final c2 = Completer<bool>();

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r1', sessionId: 's1', studentId: 'error_student', 
          deviceIdentifier: 'd1', nonce: 'n1', timestamp: 1
        ),
        completer: c1,
      ));

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r2', sessionId: 's2', studentId: 'good_student', 
          deviceIdentifier: 'd2', nonce: 'n2', timestamp: 2
        ),
        completer: c2,
      ));

      // First one should fail
      expect(() async => await c1.future, throwsException);

      // Second one should still succeed
      final result2 = await c2.future;
      expect(result2, isTrue);
    });

    test('Queue clear() rejects all pending requests', () async {
      final worker = QueueWorker(validator: (req) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return true;
      });

      final queue = AttendanceQueue(worker);

      final c1 = Completer<bool>();
      final c2 = Completer<bool>();

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r1', sessionId: 's1', studentId: 'stu1', 
          deviceIdentifier: 'd1', nonce: 'n1', timestamp: 1
        ),
        completer: c1,
      ));

      queue.enqueue(QueueItem(
        request: LocalAttendanceRequest(
          requestId: 'r2', sessionId: 's2', studentId: 'stu2', 
          deviceIdentifier: 'd2', nonce: 'n2', timestamp: 2
        ),
        completer: c2,
      ));

      // Setup the expectation BEFORE clearing so the error is caught
      expect(c2.future, throwsException);

      // Let it start processing the first one, then clear
      await Future.delayed(const Duration(milliseconds: 10));
      queue.clear();

      // c1 will complete naturally (it already left the queue)
      final result1 = await c1.future;
      expect(result1, isTrue);
    });
  });
}
