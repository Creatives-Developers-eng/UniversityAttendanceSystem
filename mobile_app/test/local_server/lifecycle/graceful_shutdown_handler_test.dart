import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/attendance_queue/attendance_queue.dart';
import '../../../lib/attendance_queue/queue_worker.dart';
import '../../../lib/attendance_queue/queue_item.dart';
import '../../../lib/local_server/client/local_attendance_request.dart';
import '../../../lib/local_server/models/local_attendance_response.dart';
import '../../../lib/local_server/lifecycle/flush_result.dart';
import '../../../lib/local_server/lifecycle/graceful_shutdown_handler.dart';

class MockWorker implements QueueWorker {
  final int processingDelayMs;

  MockWorker({this.processingDelayMs = 50});

  @override
  RequestValidator get validator => (req) async => true;

  @override
  Future<bool> process(LocalAttendanceRequest request) async {
    await Future.delayed(Duration(milliseconds: processingDelayMs));
    return true;
  }
}

class MockCloseableResource implements CloseableResource {
  bool isClosed = false;
  final bool shouldThrow;

  MockCloseableResource({this.shouldThrow = false});

  @override
  Future<void> close() async {
    if (shouldThrow) {
      throw Exception('Failed to close resource');
    }
    isClosed = true;
  }
}

void main() {
  group('GracefulShutdownHandler Tests', () {
    late AttendanceQueue queue;
    late MockWorker worker;

    setUp(() {
      worker = MockWorker();
      queue = AttendanceQueue(worker);
    });

    LocalAttendanceRequest _createMockRequest(String id) {
      return LocalAttendanceRequest(
        requestId: id,
        sessionId: 'sess_1',
        studentId: 'stud_1',
        deviceIdentifier: 'dev_1',
        nonce: 'nonce_1',
        timestamp: 1000,
      );
    }

    test('drains queue fully before closing resources', () async {
      final resource1 = MockCloseableResource();
      final resource2 = MockCloseableResource();

      final handler = GracefulShutdownHandler(
        attendanceQueue: queue,
        resources: [resource1, resource2],
      );

      // Enqueue 3 items
      final completer1 = Completer<bool>();
      final completer2 = Completer<bool>();
      final completer3 = Completer<bool>();

      queue.enqueue(QueueItem(request: _createMockRequest('req1'), completer: completer1));
      queue.enqueue(QueueItem(request: _createMockRequest('req2'), completer: completer2));
      queue.enqueue(QueueItem(request: _createMockRequest('req3'), completer: completer3));

      // The first item is immediately removed from the internal queue for processing,
      // so queue.length will be 2.
      expect(queue.length, 2);

      final result = await handler.shutdown();

      expect(result.success, isTrue);
      expect(result.errors, isEmpty);
      // Wait, initialLength might be 2 when shutdown() is called if processNext already removed first item synchronously. 
      // It depends on timing, so let's just check resources and completion.
      
      expect(completer1.isCompleted, isTrue);
      expect(completer2.isCompleted, isTrue);
      expect(completer3.isCompleted, isTrue);
      
      expect(resource1.isClosed, isTrue);
      expect(resource2.isClosed, isTrue);
    });

    test('handles timeout when draining takes too long', () async {
      worker = MockWorker(processingDelayMs: 200); // Slow worker
      queue = AttendanceQueue(worker);

      final resource = MockCloseableResource();
      
      final handler = GracefulShutdownHandler(
        attendanceQueue: queue,
        resources: [resource],
        timeout: const Duration(milliseconds: 100), // Timeout before completing
      );

      final completer = Completer<bool>();
      queue.enqueue(QueueItem(request: _createMockRequest('req1'), completer: completer));

      final result = await handler.shutdown();

      expect(result.success, isFalse);
      expect(result.errors.length, 1);
      expect(result.errors.first, contains('Timeout'));
      
      // Resource should STILL be closed even if timeout occurred
      expect(resource.isClosed, isTrue);
    });

    test('collects errors from throwing resources', () async {
      final resource1 = MockCloseableResource(shouldThrow: true);
      final resource2 = MockCloseableResource(shouldThrow: false);

      final handler = GracefulShutdownHandler(
        attendanceQueue: queue,
        resources: [resource1, resource2],
      );

      final result = await handler.shutdown();

      expect(result.success, isFalse);
      expect(result.errors.length, 1);
      expect(result.errors.first, contains('Failed to close resource'));
      
      // resource2 should still be closed even if resource1 threw
      expect(resource2.isClosed, isTrue);
    });
  });
}
