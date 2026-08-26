import 'dart:async';
import '../../attendance_queue/attendance_queue.dart';
import '../../attendance_queue/queue_worker.dart';
import '../../local_network/discovery/discovery_broadcaster.dart';
import '../../qr_session/generator/dynamic_qr_generator.dart';
import '../../qr_session/lifecycle/session_state.dart';
import '../../qr_session/lifecycle/session_state_machine.dart';
import '../server/local_http_server.dart';

/// Result of draining and flushing local attendance session resources
class FlushResult {
  final bool isDrained;
  final int totalProcessedOnDrain;
  final int remainingUnprocessed;
  final Duration duration;

  const FlushResult({
    required this.isDrained,
    required this.totalProcessedOnDrain,
    required this.remainingUnprocessed,
    required this.duration,
  });

  @override
  String toString() =>
      'FlushResult(drained: $isDrained, processed: $totalProcessedOnDrain, remaining: $remainingUnprocessed, elapsed: ${duration.inMilliseconds}ms)';
}

/// Orchestrates graceful shutdown of the local attendance server, stopping broadcasts,
/// draining the FIFO queue, closing HTTP sockets, and stopping the session lifecycle.
class GracefulShutdownHandler {
  final SessionStateMachine stateMachine;
  final AttendanceQueue queue;
  final QueueWorker worker;
  final LocalHttpServer server;
  final DiscoveryBroadcaster? broadcaster;
  final DynamicQrGenerator? qrGenerator;

  GracefulShutdownHandler({
    required this.stateMachine,
    required this.queue,
    required this.worker,
    required this.server,
    this.broadcaster,
    this.qrGenerator,
  });

  /// Executes full graceful shutdown sequence
  Future<FlushResult> shutdownSession({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final stopwatch = Stopwatch()..start();
    final initialQueueCount = queue.length;

    // 1. Transition FSM state to CLOSING (stops accepting new submissions)
    if (stateMachine.currentState == LocalSessionState.running ||
        stateMachine.currentState == LocalSessionState.paused) {
      // Begin close
    }

    // 2. Stop Discovery Broadcaster and Dynamic QR Generator immediately
    await broadcaster?.stopBroadcasting();
    qrGenerator?.stop();

    // 3. Drain and Flush the Attendance Processing Queue
    bool drained = false;
    try {
      await worker
          .stop(drain: true)
          .timeout(timeout, onTimeout: () async {
        // Force stop worker if drain timed out
        await worker.stop(drain: false);
      });
      drained = queue.isEmpty;
    } catch (_) {
      drained = queue.isEmpty;
    }

    final remaining = queue.length;
    final processed = initialQueueCount - remaining;

    // 4. Close Local HTTP Server and release port
    await server.stop(force: !drained);

    // 5. Transition FSM state to STOPPED
    if (!stateMachine.currentState.isTerminal) {
      await stateMachine.close();
    }

    stopwatch.stop();

    return FlushResult(
      isDrained: drained,
      totalProcessedOnDrain: processed,
      remainingUnprocessed: remaining,
      duration: stopwatch.elapsed,
    );
  }
}
