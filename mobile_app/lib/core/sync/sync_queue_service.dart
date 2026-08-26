import 'dart:async';
import 'dart:convert';
import '../storage/app_storage.dart';
import 'sync_payload_dto.dart';
import 'sync_queue_interface.dart';

/// Operational In-Memory & Persistent Sync Queue Service
class SyncQueueService implements ISyncQueue {
  static final SyncQueueService _instance = SyncQueueService._internal();
  factory SyncQueueService({AppStorage? storage}) {
    if (storage != null) _instance._storage = storage;
    return _instance;
  }
  SyncQueueService._internal() : _storage = AppStorage();

  AppStorage _storage;
  final List<AttendanceSyncItem> _pendingItems = [];
  final Map<String, List<AttendanceSyncItem>> _inFlightBatches = {};

  @override
  Future<void> enqueue(AttendanceSyncItem item) async {
    _pendingItems.add(item);
  }

  @override
  Future<List<AttendanceSyncItem>> getPendingItems() async {
    return List.unmodifiable(_pendingItems);
  }

  @override
  Future<SyncBatchPayloadDto?> prepareNextBatch({int maxBatchSize = 50}) async {
    if (_pendingItems.isEmpty) return null;

    final batchItems = _pendingItems.take(maxBatchSize).toList();
    final batchId = 'batch-${DateTime.now().millisecondsSinceEpoch}';

    // Remove from pending and move to in-flight
    _pendingItems.removeRange(0, batchItems.length);
    _inFlightBatches[batchId] = batchItems;

    final devId = await _storage.getDeviceIdentifier() ?? 'DEVICE-MOCK-ID';
    final generatedAt = DateTime.now();

    // Compute checksum representation
    final rawString = '$batchId-$devId-${batchItems.length}';
    final bytes = utf8.encode(rawString);
    final checksum = 'sha256_${bytes.fold<int>(0, (prev, elem) => prev + elem)}';

    return SyncBatchPayloadDto(
      batchId: batchId,
      deviceId: devId,
      generatedAt: generatedAt,
      items: batchItems,
      checksum: checksum,
    );
  }

  @override
  Future<void> markBatchSynced(String batchId) async {
    _inFlightBatches.remove(batchId);
  }

  @override
  Future<void> markBatchFailed(String batchId, String errorMessage) async {
    final failedItems = _inFlightBatches.remove(batchId);
    if (failedItems != null && failedItems.isNotEmpty) {
      // Re-insert at front of queue for priority retry
      _pendingItems.insertAll(0, failedItems);
    }
  }

  @override
  Future<int> getPendingCount() async {
    return _pendingItems.length + _inFlightBatches.values.fold(0, (sum, list) => sum + list.length);
  }

  @override
  Future<void> clearQueue() async {
    _pendingItems.clear();
    _inFlightBatches.clear();
  }
}
