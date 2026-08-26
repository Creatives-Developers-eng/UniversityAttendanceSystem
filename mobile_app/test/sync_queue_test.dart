import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/sync/sync_payload_dto.dart';
import 'package:mobile_app/core/sync/sync_queue_service.dart';
import 'package:mobile_app/core/sync/sync_status.dart';

void main() {
  group('Task 10: Sync Queue Interface & DTOs Tests', () {
    late SyncQueueService queueService;

    setUp(() async {
      queueService = SyncQueueService();
      await queueService.clearQueue();
    });

    test('SyncStatus enum integrity', () {
      expect(SyncStatus.values.contains(SyncStatus.pending), true);
      expect(SyncStatus.values.contains(SyncStatus.syncing), true);
      expect(SyncStatus.values.contains(SyncStatus.synced), true);
      expect(SyncStatus.values.contains(SyncStatus.failed), true);
      expect(SyncStatus.values.contains(SyncStatus.conflict), true);
    });

    test('AttendanceSyncItem JSON serialization and deserialization', () {
      final now = DateTime.now();
      final item = AttendanceSyncItem(
        recordId: 'rec-1',
        sessionId: 'sess-1',
        studentId: 'std-1',
        studentNumber: '44101001',
        attendanceState: 'Present',
        attendanceMethod: 'QR',
        deviceFingerprint: 'FP-SHA256-HEX',
        timestamp: now,
      );

      final json = item.toJson();
      expect(json['record_id'], 'rec-1');
      expect(json['student_number'], '44101001');

      final reconstructed = AttendanceSyncItem.fromJson(json);
      expect(reconstructed.studentId, 'std-1');
      expect(reconstructed.attendanceMethod, 'QR');
    });

    test('SyncBatchPayloadDto & SyncBatchResultDto JSON serialization', () {
      final now = DateTime.now();
      final batch = SyncBatchPayloadDto(
        batchId: 'b-101',
        deviceId: 'dev-001',
        generatedAt: now,
        items: [
          AttendanceSyncItem(
            recordId: 'r-1',
            sessionId: 's-1',
            studentId: 'std-1',
            studentNumber: '44101',
            attendanceState: 'Present',
            attendanceMethod: 'QR',
            deviceFingerprint: 'FP-1',
            timestamp: now,
          ),
        ],
        checksum: 'chk_123',
      );

      final json = batch.toJson();
      expect(json['batch_id'], 'b-101');
      expect((json['items'] as List).length, 1);

      final reconstructed = SyncBatchPayloadDto.fromJson(json);
      expect(reconstructed.checksum, 'chk_123');

      // Result DTO
      final result = SyncBatchResultDto(
        batchId: 'b-101',
        syncedCount: 1,
        failedCount: 0,
        isSuccess: true,
        conflicts: const [],
        serverTimestamp: now,
      );

      final resultJson = result.toJson();
      expect(resultJson['is_success'], true);
      expect(SyncBatchResultDto.fromJson(resultJson).syncedCount, 1);
    });

    test('SyncQueueService enqueue, batch preparation, and acknowledge', () async {
      expect(await queueService.getPendingCount(), 0);

      final now = DateTime.now();
      await queueService.enqueue(
        AttendanceSyncItem(
          recordId: 'r-1',
          sessionId: 's-1',
          studentId: 'std-1',
          studentNumber: '44101',
          attendanceState: 'Present',
          attendanceMethod: 'QR',
          deviceFingerprint: 'FP-1',
          timestamp: now,
        ),
      );
      await queueService.enqueue(
        AttendanceSyncItem(
          recordId: 'r-2',
          sessionId: 's-1',
          studentId: 'std-2',
          studentNumber: '44102',
          attendanceState: 'Present',
          attendanceMethod: 'Biometric',
          deviceFingerprint: 'FP-2',
          timestamp: now,
        ),
      );

      expect(await queueService.getPendingCount(), 2);

      // Prepare batch with size = 1
      final batch1 = await queueService.prepareNextBatch(maxBatchSize: 1);
      expect(batch1 != null, true);
      expect(batch1?.items.length, 1);
      expect(batch1?.items.first.studentId, 'std-1');

      // Total count still includes in-flight items
      expect(await queueService.getPendingCount(), 2);

      // Acknowledge batch 1
      await queueService.markBatchSynced(batch1!.batchId);
      expect(await queueService.getPendingCount(), 1);

      // Prepare next batch
      final batch2 = await queueService.prepareNextBatch(maxBatchSize: 1);
      expect(batch2?.items.first.studentId, 'std-2');

      // Fail batch 2 -> items returned to pending
      await queueService.markBatchFailed(batch2!.batchId, 'Network Timeout');
      expect(await queueService.getPendingCount(), 1);

      final retryBatch = await queueService.prepareNextBatch(maxBatchSize: 1);
      expect(retryBatch?.items.first.studentId, 'std-2');

      await queueService.markBatchSynced(retryBatch!.batchId);
      expect(await queueService.getPendingCount(), 0);
    });
  });
}
