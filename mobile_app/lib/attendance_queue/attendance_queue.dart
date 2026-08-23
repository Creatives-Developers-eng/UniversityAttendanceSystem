import 'dart:async';
import 'dart:collection';
import 'queue_item.dart';
import 'queue_worker.dart';

class AttendanceQueue {
  final Queue<QueueItem> _queue = Queue<QueueItem>();
  final QueueWorker _worker;
  bool _isProcessing = false;
  Completer<void>? _drainCompleter;

  AttendanceQueue(this._worker);

  /// Enqueues an item and starts processing if the worker is idle.
  void enqueue(QueueItem item) {
    _queue.add(item);
    _processNext();
  }

  void _processNext() async {
    // If already processing or queue is empty, do nothing.
    if (_isProcessing || _queue.isEmpty) {
      return;
    }

    _isProcessing = true;
    final item = _queue.removeFirst();

    try {
      final result = await _worker.process(item.request);
      item.completer.complete(result);
    } catch (e) {
      // If the worker throws an unhandled exception, complete with error
      item.completer.completeError(e);
    } finally {
      _isProcessing = false;
      
      if (_queue.isEmpty && _drainCompleter != null) {
        if (!_drainCompleter!.isCompleted) {
          _drainCompleter!.complete();
        }
        _drainCompleter = null;
      }
      
      // Recursively process the next item. Since this is an async function,
      // it won't blow up the call stack (Dart's event loop handles it).
      _processNext();
    }
  }

  /// Returns a Future that completes when the queue is fully drained and idle.
  Future<void> drain() {
    if (_queue.isEmpty && !_isProcessing) {
      return Future.value();
    }
    
    _drainCompleter ??= Completer<void>();
    return _drainCompleter!.future;
  }


  /// Clears the queue and returns an error for all pending requests.
  void clear() {
    for (var item in _queue) {
      if (!item.completer.isCompleted) {
        item.completer.completeError(Exception('Queue cleared before processing.'));
      }
    }
    _queue.clear();
  }

  int get length => _queue.length;
}
