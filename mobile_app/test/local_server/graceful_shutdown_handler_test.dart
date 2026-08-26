import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/attendance_queue.dart';
import 'package:mobile_app/attendance_queue/queue_item.dart';
import 'package:mobile_app/attendance_queue/queue_worker.dart';
import 'package:mobile_app/local_network/discovery/discovery_broadcaster.dart';
import 'package:mobile_app/local_server/lifecycle/graceful_shutdown_handler.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/local_server/server/local_http_server.dart';
import 'package:mobile_app/qr_session/generator/dynamic_qr_generator.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';

void main() {
  group('Task 14: Graceful Shutdown & Queue Drain Tests', () {
    test('GracefulShutdownHandler drains all pending items, stops server and transitions FSM to STOPPED', () async {
      // 1. Setup Session FSM
      final context = LocalSessionContext(
        sessionId: 'session-drain-101',
        subjectId: 'sub-db',
        sectionId: 'sec-1',
        delegateId: 'del-1',
        createdAt: DateTime.now(),
      );
      final fsm = SessionStateMachine(initialContext: context);
      await fsm.start();
      expect(fsm.currentState, LocalSessionState.running);

      // 2. Setup Server
      final server = LocalHttpServer();
      await server.start(address: '127.0.0.1');
      expect(server.isListening, isTrue);

      // 3. Setup Queue and Worker
      final queue = AttendanceQueue();
      final List<String> processedIds = [];

      final worker = QueueWorker(
        queue: queue,
        processor: (req) async {
          processedIds.add(req.requestId);
          return LocalAttendanceResponse.accepted(
            requestId: req.requestId,
            confirmationSignature: 'sig-${req.requestId}',
          );
        },
      );
      worker.start();

      // Enqueue 3 pending items
      for (int i = 1; i <= 3; i++) {
        queue.enqueue(
          QueueItem(
            id: 'item-$i',
            request: LocalAttendanceRequest(
              requestId: 'req-$i',
              sessionId: 'session-drain-101',
              studentId: 'std-$i',
              deviceIdentifier: 'dev-$i',
              nonce: 'nonce-$i',
              timestamp: DateTime.now().millisecondsSinceEpoch,
            ),
            enqueuedAt: DateTime.now(),
          ),
        );
      }

      expect(queue.length, 3);

      // 4. Setup Broadcaster and QR Generator
      final broadcaster = DiscoveryBroadcaster();
      final qrGen = DynamicQrGenerator(
        sessionId: 'session-drain-101',
        serverIp: '127.0.0.1',
        port: server.port!,
        secretKey: 'key-123',
      );
      qrGen.start();

      // 5. Execute Graceful Shutdown
      final shutdownHandler = GracefulShutdownHandler(
        stateMachine: fsm,
        queue: queue,
        worker: worker,
        server: server,
        broadcaster: broadcaster,
        qrGenerator: qrGen,
      );

      final flushResult = await shutdownHandler.shutdownSession(
        timeout: const Duration(seconds: 3),
      );

      // 6. Verify Results
      expect(flushResult.isDrained, isTrue);
      expect(flushResult.remainingUnprocessed, 0);
      expect(processedIds.length, 3);
      expect(queue.isEmpty, isTrue);
      expect(server.isListening, isFalse);
      expect(qrGen.isGenerating, isFalse);
      expect(fsm.currentState, LocalSessionState.stopped);
    });
  });
}
