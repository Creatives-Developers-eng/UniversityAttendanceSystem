import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/attendance_queue/attendance_queue.dart';
import 'package:mobile_app/attendance_queue/idempotency/idempotency_cache.dart';
import 'package:mobile_app/attendance_queue/queue_item.dart';
import 'package:mobile_app/attendance_queue/queue_worker.dart';
import 'package:mobile_app/local_server/auth/local_request_authorizer.dart';
import 'package:mobile_app/local_server/client/student_local_http_client.dart';
import 'package:mobile_app/local_server/models/local_attendance_request.dart';
import 'package:mobile_app/local_server/server/http_router.dart';
import 'package:mobile_app/local_server/server/local_http_server.dart';
import 'package:mobile_app/qr_session/guard/session_guard.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';

void main() {
  group('Task 16: Stress 50 Concurrent Clients Simulation Tests', () {
    late LocalHttpServer server;
    late AttendanceQueue queue;
    late QueueWorker worker;
    late IdempotencyCache idempotencyCache;
    late LocalRequestAuthorizer authorizer;
    late SessionGuard sessionGuard;
    late int serverPort;

    final Set<String> enrolledStudents = {
      for (int i = 1; i <= 50; i++) 'student-$i',
    };

    final Map<String, String> registeredDevices = {
      for (int i = 1; i <= 50; i++) 'student-$i': 'hw-device-uuid-$i',
    };

    setUp(() async {
      final context = LocalSessionContext(
        sessionId: 'session-stress-50',
        subjectId: 'sub-os',
        sectionId: 'sec-1',
        delegateId: 'del-1',
        createdAt: DateTime.now(),
      );
      final fsm = SessionStateMachine(initialContext: context);
      await fsm.start();

      queue = AttendanceQueue(maxCapacity: 500);
      idempotencyCache = IdempotencyCache();
      authorizer = LocalRequestAuthorizer(
        expectedSessionToken: 'live-session-token-777',
        enrolledStudentIds: enrolledStudents,
        studentDeviceBindings: registeredDevices,
        serverSecretKey: 'delegate-server-master-secret',
      );
      sessionGuard = SessionGuard(stateMachine: fsm);

      worker = QueueWorker(
        queue: queue,
        processor: (req) async {
          // Worker verification logic
          if (idempotencyCache.hasStudentAttended(
            studentId: req.studentId,
            sessionId: req.sessionId,
          )) {
            return LocalAttendanceResponse.duplicate(requestId: req.requestId);
          }

          final sig = authorizer.generateConfirmationSignature(
            requestId: req.requestId,
            studentId: req.studentId,
            timestamp: req.timestamp,
          );

          final acceptedResponse = LocalAttendanceResponse.accepted(
            requestId: req.requestId,
            confirmationSignature: sig,
          );

          idempotencyCache.recordSuccess(
            requestId: req.requestId,
            studentId: req.studentId,
            sessionId: req.sessionId,
            nonce: req.nonce,
            response: acceptedResponse,
          );

          return acceptedResponse;
        },
      );
      worker.start();

      server = LocalHttpServer();
      server.setSessionContext(
        sessionId: 'session-stress-50',
        mode: 'dynamic_qr',
      );

      // Server attendance handler
      server.setAttendanceHandler((req, body) async {
        if (body == null) {
          await HttpRouter.sendJson(
            req,
            HttpStatus.badRequest,
            {'status': 'REJECTED', 'error': 'MISSING_BODY'},
          );
          return;
        }

        final attReq = LocalAttendanceRequest.fromJson(body);

        // 1. Guard check
        final guardCheck = sessionGuard.validateIncomingRequest(
          targetSessionId: attReq.sessionId,
          requestTimestamp: attReq.timestamp,
        );

        if (!guardCheck.isValid) {
          await HttpRouter.sendJson(
            req,
            HttpStatus.forbidden,
            LocalAttendanceResponse.rejected(
              requestId: attReq.requestId,
              errorCode: guardCheck.errorCode ?? 'GUARD_REJECTED',
              message: guardCheck.errorMessage ?? 'Guard check failed',
            ).toJson(),
          );
          return;
        }

        // 2. Auth check
        final token = req.headers.value('X-Session-Token');
        final authCheck = authorizer.authorizeRequest(
          request: attReq,
          requestSessionToken: token,
        );

        if (!authCheck.isAuthorized) {
          await HttpRouter.sendJson(
            req,
            HttpStatus.forbidden,
            LocalAttendanceResponse.rejected(
              requestId: attReq.requestId,
              errorCode: authCheck.errorCode ?? 'AUTH_REJECTED',
              message: authCheck.errorMessage ?? 'Auth check failed',
            ).toJson(),
          );
          return;
        }

        // 3. Idempotency check
        if (idempotencyCache.hasRequestId(attReq.requestId)) {
          final cached = idempotencyCache.getCachedResponse(attReq.requestId);
          await HttpRouter.sendJson(req, HttpStatus.ok, cached?.toJson() ?? {});
          return;
        }

        if (idempotencyCache.hasStudentAttended(
          studentId: attReq.studentId,
          sessionId: attReq.sessionId,
        )) {
          await HttpRouter.sendJson(
            req,
            HttpStatus.conflict,
            LocalAttendanceResponse.duplicate(requestId: attReq.requestId).toJson(),
          );
          return;
        }

        // 4. Enqueue and process
        final sig = authorizer.generateConfirmationSignature(
          requestId: attReq.requestId,
          studentId: attReq.studentId,
          timestamp: attReq.timestamp,
        );

        final acceptedResponse = LocalAttendanceResponse.accepted(
          requestId: attReq.requestId,
          confirmationSignature: sig,
        );

        idempotencyCache.recordSuccess(
          requestId: attReq.requestId,
          studentId: attReq.studentId,
          sessionId: attReq.sessionId,
          nonce: attReq.nonce,
          response: acceptedResponse,
        );

        queue.enqueue(
          QueueItem(
            id: attReq.requestId,
            request: attReq,
            state: QueueItemState.accepted,
            enqueuedAt: DateTime.now(),
            response: acceptedResponse,
          ),
        );

        await HttpRouter.sendJson(req, HttpStatus.ok, acceptedResponse.toJson());
      });

      serverPort = await server.start(address: '127.0.0.1');
    });

    tearDown(() async {
      await worker.dispose();
      await server.stop(force: true);
      idempotencyCache.clearAll();
    });

    test('50 concurrent student clients send attendance simultaneously under high load', () async {
      final clients = List.generate(
        50,
        (_) => StudentLocalHttpClient(timeout: const Duration(seconds: 5)),
      );

      final stopwatch = Stopwatch()..start();

      // Launch 50 parallel requests
      final futures = <Future<LocalAttendanceResponse>>[];

      // 45 Valid students (student-1 to student-45)
      for (int i = 1; i <= 45; i++) {
        final req = LocalAttendanceRequest(
          requestId: 'req-stress-$i',
          sessionId: 'session-stress-50',
          studentId: 'student-$i',
          deviceIdentifier: 'hw-device-uuid-$i',
          nonce: 'nonce-$i-unique',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );

        futures.add(
          clients[i - 1].submitAttendance(
            baseUrl: '127.0.0.1:$serverPort',
            request: req,
            sessionToken: 'live-session-token-777',
          ),
        );
      }

      // 3 Duplicate attempts (re-submitting student-1, student-2, student-3)
      for (int i = 1; i <= 3; i++) {
        final dupReq = LocalAttendanceRequest(
          requestId: 'req-dup-stress-$i',
          sessionId: 'session-stress-50',
          studentId: 'student-$i', // Already submitting in student-$i
          deviceIdentifier: 'hw-device-uuid-$i',
          nonce: 'nonce-dup-$i',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );

        futures.add(
          clients[45 + i - 1].submitAttendance(
            baseUrl: '127.0.0.1:$serverPort',
            request: dupReq,
            sessionToken: 'live-session-token-777',
          ),
        );
      }

      // 2 Invalid attempts (student-999 not enrolled, student-10 with wrong device)
      final unEnrolledReq = LocalAttendanceRequest(
        requestId: 'req-unenrolled-999',
        sessionId: 'session-stress-50',
        studentId: 'student-999', // Not enrolled
        deviceIdentifier: 'hw-device-uuid-999',
        nonce: 'nonce-unenrolled',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      futures.add(
        clients[48].submitAttendance(
          baseUrl: '127.0.0.1:$serverPort',
          request: unEnrolledReq,
          sessionToken: 'live-session-token-777',
        ),
      );

      final wrongDeviceReq = LocalAttendanceRequest(
        requestId: 'req-wrong-dev-10',
        sessionId: 'session-stress-50',
        studentId: 'student-10',
        deviceIdentifier: 'attacker-hw-uuid-unknown', // Mismatched device
        nonce: 'nonce-wrong-dev',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );
      futures.add(
        clients[49].submitAttendance(
          baseUrl: '127.0.0.1:$serverPort',
          request: wrongDeviceReq,
          sessionToken: 'live-session-token-777',
        ),
      );

      // Await all 50 concurrent requests
      final responses = await Future.wait(futures);
      stopwatch.stop();

      // Close all client instances
      for (final client in clients) {
        client.close();
      }

      // Assertions
      expect(responses.length, 50);

      final successful = responses.where((r) => r.isSuccess).toList();
      final rejected = responses.where((r) => !r.isSuccess).toList();

      expect(successful.length, 45); // All 45 valid students accepted
      expect(rejected.length, 5); // 3 duplicates + 2 invalid rejected

      // Verify each successful response has HMAC confirmation
      for (final res in successful) {
        expect(res.confirmationSignature, isNotNull);
        expect(res.confirmationSignature!.length, 64);
      }

      // Verify latency
      final totalElapsedMs = stopwatch.elapsedMilliseconds;
      expect(totalElapsedMs, lessThan(3000)); // All 50 handled in < 3s
    });
  });
}
