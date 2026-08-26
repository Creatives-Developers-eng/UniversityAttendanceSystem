import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/attendance_queue.dart';
import 'package:mobile_app/attendance_queue/queue_item.dart';
import 'package:mobile_app/attendance_queue/queue_worker.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';

void main() {
  group('Task 10: Attendance Queue & Worker Tests', () {
    LocalAttendanceRequest createSampleRequest(String id, {String studentId = 'std-1'}) {
      return LocalAttendanceRequest(
        requestId: id,
        sessionId: 'session-101',
        studentId: studentId,
        deviceIdentifier: 'device-xyz',
        nonce: 'nonce-123',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
    }

    test('AttendanceQueue enqueues and dequeues in strict FIFO order and respects capacity', () {
      final queue = AttendanceQueue(maxCapacity: 3);
      expect(queue.isEmpty, isTrue);

      final item1 = QueueItem(
        id: 'item-1',
        request: createSampleRequest('req-1'),
        enqueuedAt: DateTime.now(),
      );
      final item2 = QueueItem(
        id: 'item-2',
        request: createSampleRequest('req-2'),
        enqueuedAt: DateTime.now(),
      );
      final item3 = QueueItem(
        id: 'item-3',
        request: createSampleRequest('req-3'),
        enqueuedAt: DateTime.now(),
      );

      queue.enqueue(item1);
      queue.enqueue(item2);
      queue.enqueue(item3);

      expect(queue.length, 3);
      expect(queue.isFull, isTrue);

      // Attempting to exceed capacity throws QueueFullException
      final overflowItem = QueueItem(
        id: 'item-4',
        request: createSampleRequest('req-4'),
        enqueuedAt: DateTime.now(),
      );
      expect(() => queue.enqueue(overflowItem), throwsA(isA<QueueFullException>()));

      // Dequeue in FIFO order
      expect(queue.dequeue()?.id, 'item-1');
      expect(queue.dequeue()?.id, 'item-2');
      expect(queue.dequeue()?.id, 'item-3');
      expect(queue.isEmpty, isTrue);
      expect(queue.dequeue(), isNull);
    });

    test('QueueWorker processes queued requests sequentially and updates item states', () async {
      final queue = AttendanceQueue();
      final List<QueueItem> processedList = [];

      final worker = QueueWorker(
        queue: queue,
        processor: (request) async {
          if (request.studentId == 'std-rejected') {
            return LocalAttendanceResponse(
              status: 'REJECTED',
              requestId: request.requestId,
              requestState: 'Rejected',
              timestamp: DateTime.now().millisecondsSinceEpoch,
              errorCode: 'STUDENT_NOT_ENROLLED',
            );
          }
          return LocalAttendanceResponse(
            status: 'SUCCESS',
            requestId: request.requestId,
            requestState: 'Accepted',
            timestamp: DateTime.now().millisecondsSinceEpoch,
            confirmationSignature: 'sig-accepted-${request.requestId}',
          );
        },
      );

      worker.onProcessed.listen(processedList.add);
      worker.start();
      expect(worker.isRunning, isTrue);

      queue.enqueue(
        QueueItem(
          id: 'q-1',
          request: createSampleRequest('req-1', studentId: 'std-valid-1'),
          enqueuedAt: DateTime.now(),
        ),
      );
      queue.enqueue(
        QueueItem(
          id: 'q-2',
          request: createSampleRequest('req-2', studentId: 'std-rejected'),
          enqueuedAt: DateTime.now(),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(processedList.length, 2);
      expect(processedList[0].state, QueueItemState.accepted);
      expect(processedList[0].response?.isSuccess, isTrue);

      expect(processedList[1].state, QueueItemState.rejected);
      expect(processedList[1].rejectionReason, 'STUDENT_NOT_ENROLLED');

      await worker.stop();
      await worker.dispose();
      expect(worker.isRunning, isFalse);
    });

    test('QueueWorker handles processor exceptions and pauses/resumes properly', () async {
      final queue = AttendanceQueue();
      final List<QueueItem> processedList = [];

      final worker = QueueWorker(
        queue: queue,
        processor: (request) async {
          throw Exception('Database lock timeout');
        },
      );

      worker.onProcessed.listen(processedList.add);
      worker.start();

      worker.pause();
      expect(worker.isPaused, isTrue);

      queue.enqueue(
        QueueItem(
          id: 'q-err',
          request: createSampleRequest('req-err'),
          enqueuedAt: DateTime.now(),
        ),
      );

      // Should not process while paused
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(processedList.isEmpty, isTrue);

      // Resume
      worker.resume();
      expect(worker.isPaused, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(processedList.length, 1);
      expect(processedList[0].state, QueueItemState.failed);
      expect(processedList[0].rejectionReason, contains('Database lock timeout'));

      await worker.dispose();
    });
  });
}
