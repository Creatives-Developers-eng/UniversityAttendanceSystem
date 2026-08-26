import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/attendance_queue.dart';
import 'package:mobile_app/attendance_queue/queue_item.dart';
import 'package:mobile_app/local_network/recovery/network_failure_recovery.dart';
import 'package:mobile_app/local_network/recovery/queue_snapshot.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';

void main() {
  group('Task 15: Network Failure Recovery Tests', () {
    test('QueueSnapshot serialization and deserialization integrity', () {
      final sampleItem = QueueItem(
        id: 'q-snap-1',
        request: const LocalAttendanceRequest(
          requestId: 'req-snap-1',
          sessionId: 'session-rec-1',
          studentId: 'std-rec-1',
          deviceIdentifier: 'dev-1',
          nonce: 'nonce-1',
          timestamp: 1770854400000,
        ),
        state: QueueItemState.received,
        enqueuedAt: DateTime.now(),
      );

      final snapshot = QueueSnapshot(
        sessionId: 'session-rec-1',
        capturedAt: DateTime.now(),
        pendingItems: [sampleItem],
        totalAccepted: 10,
        totalRejected: 2,
      );

      final serialized = snapshot.serialize();
      final restored = QueueSnapshot.deserialize(serialized);

      expect(restored, isNotNull);
      expect(restored!.sessionId, 'session-rec-1');
      expect(restored.totalAccepted, 10);
      expect(restored.totalRejected, 2);
      expect(restored.pendingItems.length, 1);
      expect(restored.pendingItems.first.id, 'q-snap-1');
    });

    test('NetworkFailureRecovery captures snapshot and restores session and pending queue items', () async {
      final recovery = NetworkFailureRecovery();
      final queue = AttendanceQueue();

      final context = LocalSessionContext(
        sessionId: 'session-failover-999',
        subjectId: 'sub-os',
        sectionId: 'sec-1',
        delegateId: 'del-1',
        createdAt: DateTime.now(),
        totalAccepted: 5,
      );

      final fsm = SessionStateMachine(initialContext: context);

      // Add 2 pending items
      for (int i = 1; i <= 2; i++) {
        queue.enqueue(
          QueueItem(
            id: 'item-$i',
            request: LocalAttendanceRequest(
              requestId: 'req-$i',
              sessionId: 'session-failover-999',
              studentId: 'std-$i',
              deviceIdentifier: 'dev-$i',
              nonce: 'nonce-$i',
              timestamp: DateTime.now().millisecondsSinceEpoch,
            ),
            state: QueueItemState.received,
            enqueuedAt: DateTime.now(),
          ),
        );
      }

      // 1. Capture snapshot before failure
      await recovery.captureAndSaveSnapshot(
        sessionId: 'session-failover-999',
        queue: queue,
        totalAccepted: 5,
        totalRejected: 1,
      );

      // 2. Simulate complete failure (clear queue and reset context)
      queue.clear();
      expect(queue.isEmpty, isTrue);

      // 3. Restore state
      final restored = await recovery.restoreSessionState(
        sessionId: 'session-failover-999',
        queue: queue,
        stateMachine: fsm,
      );

      expect(restored, isTrue);
      expect(queue.length, 2);
      expect(queue.dequeue()?.id, 'item-1');
      expect(queue.dequeue()?.id, 'item-2');
      expect(fsm.context?.totalAccepted, 5);
      expect(fsm.context?.totalRejected, 1);

      // 4. Clear snapshot
      await recovery.clearSnapshot('session-failover-999');
      final afterClear = await recovery.loadSnapshot('session-failover-999');
      expect(afterClear, isNull);
    });
  });
}
