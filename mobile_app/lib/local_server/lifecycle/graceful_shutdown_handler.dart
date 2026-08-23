import 'dart:async';
import '../../attendance_queue/attendance_queue.dart';
import 'flush_result.dart';

abstract class CloseableResource {
  Future<void> close();
}

class GracefulShutdownHandler {
  final AttendanceQueue attendanceQueue;
  final List<CloseableResource> resources;
  final Duration timeout;

  GracefulShutdownHandler({
    required this.attendanceQueue,
    required this.resources,
    this.timeout = const Duration(seconds: 10),
  });

  /// Drains the queue and closes all resources.
  Future<FlushResult> shutdown() async {
    int initialLength = attendanceQueue.length;
    List<String> errors = [];

    try {
      // 1. Drain the queue with a timeout
      await attendanceQueue.drain().timeout(timeout);
    } on TimeoutException {
      errors.add('Timeout while draining the attendance queue.');
    } catch (e) {
      errors.add('Error while draining queue: $e');
    }

    // 2. Close all resources (Sockets, Servers, etc.)
    for (var resource in resources) {
      try {
        await resource.close();
      } catch (e) {
        errors.add('Error closing resource: $e');
      }
    }

    return FlushResult(
      success: errors.isEmpty,
      drainedItemsCount: initialLength, 
      errors: errors,
    );
  }
}
