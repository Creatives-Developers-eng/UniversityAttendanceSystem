import 'dart:async';
import '../../../attendance_queue/attendance_queue.dart';
import '../../../attendance_queue/queue_item.dart';
import '../../../qr_session/lifecycle/session_state_machine.dart';
import 'queue_snapshot.dart';

typedef SnapshotStorageSave = Future<void> Function(String key, String data);
typedef SnapshotStorageLoad = Future<String?> Function(String key);
typedef SnapshotStorageDelete = Future<void> Function(String key);

/// Handles local session recovery in event of network disconnection, app crash, or hotspot reboot
class NetworkFailureRecovery {
  final Map<String, String> _inMemoryStorage = {};
  final SnapshotStorageSave? _customSave;
  final SnapshotStorageLoad? _customLoad;
  final SnapshotStorageDelete? _customDelete;

  NetworkFailureRecovery({
    SnapshotStorageSave? customSave,
    SnapshotStorageLoad? customLoad,
    SnapshotStorageDelete? customDelete,
  })  : _customSave = customSave,
        _customLoad = customLoad,
        _customDelete = customDelete;

  String _getStorageKey(String sessionId) => 'uas_recovery_snapshot_$sessionId';

  /// Captures and persists a snapshot of the current session and pending queue items
  Future<void> captureAndSaveSnapshot({
    required String sessionId,
    required AttendanceQueue queue,
    int totalAccepted = 0,
    int totalRejected = 0,
  }) async {
    final snapshot = QueueSnapshot(
      sessionId: sessionId,
      capturedAt: DateTime.now(),
      pendingItems: List<QueueItem>.from(queue.snapshot),
      totalAccepted: totalAccepted,
      totalRejected: totalRejected,
    );

    final serialized = snapshot.serialize();
    final key = _getStorageKey(sessionId);

    _inMemoryStorage[key] = serialized;

    final saveFn = _customSave;
    if (saveFn != null) {
      await saveFn(key, serialized);
    }
  }

  /// Loads the latest saved snapshot for a session
  Future<QueueSnapshot?> loadSnapshot(String sessionId) async {
    final key = _getStorageKey(sessionId);
    String? serialized = _inMemoryStorage[key];

    final loadFn = _customLoad;
    if (serialized == null && loadFn != null) {
      serialized = await loadFn(key);
    }

    if (serialized != null) {
      return QueueSnapshot.deserialize(serialized);
    }
    return null;
  }

  /// Restores session state and re-enqueues pending attendance items into the queue
  Future<bool> restoreSessionState({
    required String sessionId,
    required AttendanceQueue queue,
    SessionStateMachine? stateMachine,
  }) async {
    final snapshot = await loadSnapshot(sessionId);
    if (snapshot == null) return false;

    // 1. Restore FSM Counters and Context
    if (stateMachine != null) {
      final existingContext = stateMachine.context;
      if (existingContext != null) {
        stateMachine.setContext(
          existingContext.copyWith(
            totalAccepted: snapshot.totalAccepted,
            totalRejected: snapshot.totalRejected,
          ),
        );
      }
    }

    // 2. Re-enqueue only pending/unprocessed items
    for (final item in snapshot.pendingItems) {
      if (item.state == QueueItemState.received ||
          item.state == QueueItemState.validating) {
        if (!queue.isFull) {
          queue.enqueue(item);
        }
      }
    }

    return true;
  }

  /// Clears saved snapshot once session is completely synced or closed
  Future<void> clearSnapshot(String sessionId) async {
    final key = _getStorageKey(sessionId);
    _inMemoryStorage.remove(key);

    final deleteFn = _customDelete;
    if (deleteFn != null) {
      await deleteFn(key);
    }
  }
}
