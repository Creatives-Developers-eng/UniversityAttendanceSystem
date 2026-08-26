import 'dart:async';
import 'dart:collection';
import 'queue_item.dart';

/// Exception thrown when queue capacity limit is reached
class QueueFullException implements Exception {
  final int capacity;

  const QueueFullException(this.capacity);

  @override
  String toString() => 'QueueFullException: Local attendance queue capacity of $capacity items reached';
}

/// In-memory FIFO queue designed for buffering concurrent attendance requests on the Delegate server
class AttendanceQueue {
  final int maxCapacity;
  final Queue<QueueItem> _queue = Queue<QueueItem>();
  final StreamController<QueueItem> _enqueueController = StreamController<QueueItem>.broadcast();

  AttendanceQueue({this.maxCapacity = 500});

  /// Current number of pending items in the queue
  int get length => _queue.length;

  /// Whether the queue is completely empty
  bool get isEmpty => _queue.isEmpty;

  /// Whether the queue is not empty
  bool get isNotEmpty => _queue.isNotEmpty;

  /// Whether the queue has reached max capacity
  bool get isFull => _queue.length >= maxCapacity;

  /// Stream of items enqueued
  Stream<QueueItem> get onEnqueued => _enqueueController.stream;

  /// Enqueues a new item into the FIFO queue
  bool enqueue(QueueItem item) {
    if (isFull) {
      throw QueueFullException(maxCapacity);
    }

    _queue.addLast(item);
    if (!_enqueueController.isClosed) {
      _enqueueController.add(item);
    }
    return true;
  }

  /// Dequeues the next item in FIFO order
  QueueItem? dequeue() {
    if (isEmpty) return null;
    return _queue.removeFirst();
  }

  /// Peeks at the next item in line without removing it
  QueueItem? peek() {
    if (isEmpty) return null;
    return _queue.first;
  }

  /// Returns an immutable snapshot list of all current items in queue
  List<QueueItem> get snapshot => List<QueueItem>.unmodifiable(_queue);

  /// Clears all items from the queue
  void clear() {
    _queue.clear();
  }

  void dispose() {
    clear();
    if (!_enqueueController.isClosed) {
      _enqueueController.close();
    }
  }
}
