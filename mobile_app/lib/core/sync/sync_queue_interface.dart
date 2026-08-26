import 'dart:async';
import 'sync_payload_dto.dart';

/// Abstract Contract for Offline Attendance Synchronization Queue
abstract class ISyncQueue {
  /// Add single or multiple attendance records into the offline pending queue
  Future<void> enqueue(AttendanceSyncItem item);

  /// Get list of currently pending attendance records
  Future<List<AttendanceSyncItem>> getPendingItems();

  /// Prepare the next batch payload ready to be sent to POST /api/v1/sync
  Future<SyncBatchPayloadDto?> prepareNextBatch({int maxBatchSize = 50});

  /// Acknowledge that a batch has been successfully saved on backend
  Future<void> markBatchSynced(String batchId);

  /// Mark that a batch transmission failed and re-enqueue records for next retry
  Future<void> markBatchFailed(String batchId, String errorMessage);

  /// Get total count of unsynchronized attendance items
  Future<int> getPendingCount();

  /// Clear the entire queue (Factory reset / session reset)
  Future<void> clearQueue();
}
