import 'dart:async';
import '../local_server/models/local_attendance_request.dart';
import 'attendance_queue.dart';
import 'queue_item.dart';

typedef ItemProcessor = Future<LocalAttendanceResponse> Function(LocalAttendanceRequest request);

/// Dedicated background worker processing attendance requests sequentially from AttendanceQueue
class QueueWorker {
  final AttendanceQueue _queue;
  final ItemProcessor _processor;

  bool _isRunning = false;
  bool _isPaused = false;
  bool _isProcessingLoopActive = false;

  final StreamController<QueueItem> _processedController =
      StreamController<QueueItem>.broadcast();

  QueueWorker({
    required AttendanceQueue queue,
    required ItemProcessor processor,
  })  : _queue = queue,
        _processor = processor;

  /// Whether the worker is actively running
  bool get isRunning => _isRunning;

  /// Whether the worker is temporarily paused
  bool get isPaused => _isPaused;

  /// Stream of completed/processed items
  Stream<QueueItem> get onProcessed => _processedController.stream;

  /// Starts the worker and listens for enqueued items
  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _isPaused = false;

    // Trigger processing if items already exist
    _scheduleProcessing();

    // Listen for new items arriving
    _queue.onEnqueued.listen((_) {
      if (_isRunning && !_isPaused) {
        _scheduleProcessing();
      }
    });
  }

  /// Pauses item processing
  void pause() {
    _isPaused = true;
  }

  /// Resumes item processing
  void resume() {
    if (!_isRunning) {
      start();
      return;
    }
    _isPaused = false;
    _scheduleProcessing();
  }

  void _scheduleProcessing() {
    if (_isProcessingLoopActive) return;
    _isProcessingLoopActive = true;
    scheduleMicrotask(_processNextBatch);
  }

  Future<void> _processNextBatch() async {
    while (_isRunning && !_isPaused && _queue.isNotEmpty) {
      final item = _queue.dequeue();
      if (item == null) break;

      // 1. Mark as validating
      final validatingItem = item.copyWith(
        state: QueueItemState.validating,
      );

      try {
        // 2. Process via processor
        final response = await _processor(validatingItem.request);

        // 3. Mark final result
        final finalState = response.isSuccess
            ? QueueItemState.accepted
            : QueueItemState.rejected;

        final processedItem = validatingItem.copyWith(
          state: finalState,
          processedAt: DateTime.now(),
          response: response,
          rejectionReason: response.errorCode,
        );

        if (!_processedController.isClosed) {
          _processedController.add(processedItem);
        }
      } catch (e) {
        final failedItem = validatingItem.copyWith(
          state: QueueItemState.failed,
          processedAt: DateTime.now(),
          rejectionReason: e.toString(),
        );

        if (!_processedController.isClosed) {
          _processedController.add(failedItem);
        }
      }
    }

    _isProcessingLoopActive = false;
  }

  /// Stops the worker, optionally draining the remaining queue items before exiting
  Future<void> stop({bool drain = true}) async {
    if (drain && _queue.isNotEmpty) {
      // Process remaining items before stopping
      await _processNextBatch();
    }
    _isRunning = false;
    _isPaused = false;
  }

  /// Disposes the worker and closes stream
  Future<void> dispose() async {
    await stop(drain: false);
    if (!_processedController.isClosed) {
      await _processedController.close();
    }
  }
}
