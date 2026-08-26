import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/qr_session/guard/session_guard.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';

void main() {
  group('Task 05: Session Guard & Access Validator Tests', () {
    late SessionStateMachine stateMachine;
    late SessionGuard guard;
    late int nowMs;

    setUp(() async {
      final context = LocalSessionContext(
        sessionId: 'active-session-uuid',
        subjectId: 'sub-101',
        sectionId: 'sec-202',
        delegateId: 'del-303',
        createdAt: DateTime.now(),
        mode: 'dynamic_qr',
      );

      stateMachine = SessionStateMachine(initialContext: context);
      await stateMachine.start();

      guard = SessionGuard(
        stateMachine: stateMachine,
        maxStaleDeltaMs: 30000, // 30s
        expectedSessionToken: 'valid-secret-token',
      );

      nowMs = DateTime.now().millisecondsSinceEpoch;
    });

    test('SessionGuard accepts valid fresh request on running session', () {
      final result = guard.validateIncomingRequest(
        targetSessionId: 'active-session-uuid',
        requestTimestamp: nowMs,
        sessionToken: 'valid-secret-token',
        currentServerTimeMs: nowMs,
      );

      expect(result.isValid, isTrue);
      expect(result.errorCode, isNull);

      // Should not throw
      expect(
        () => guard.enforceValidRequest(
          targetSessionId: 'active-session-uuid',
          requestTimestamp: nowMs,
          sessionToken: 'valid-secret-token',
          currentServerTimeMs: nowMs,
        ),
        returnsNormally,
      );
    });

    test('SessionGuard rejects request when session is paused or stopped', () async {
      stateMachine.pause();

      final result = guard.validateIncomingRequest(
        targetSessionId: 'active-session-uuid',
        requestTimestamp: nowMs,
        sessionToken: 'valid-secret-token',
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'SESSION_NOT_ACTIVE');

      expect(
        () => guard.enforceValidRequest(
          targetSessionId: 'active-session-uuid',
          requestTimestamp: nowMs,
          sessionToken: 'valid-secret-token',
        ),
        throwsA(isA<SessionInactiveException>()),
      );
    });

    test('SessionGuard rejects request with mismatched sessionId', () {
      final result = guard.validateIncomingRequest(
        targetSessionId: 'wrong-session-uuid',
        requestTimestamp: nowMs,
        sessionToken: 'valid-secret-token',
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'SESSION_MISMATCH');

      expect(
        () => guard.enforceValidRequest(
          targetSessionId: 'wrong-session-uuid',
          requestTimestamp: nowMs,
          sessionToken: 'valid-secret-token',
        ),
        throwsA(isA<SessionMismatchException>()),
      );
    });

    test('SessionGuard rejects stale timestamp requests (> 30s delta)', () {
      final staleTimestamp = nowMs - 45000; // 45s ago

      final result = guard.validateIncomingRequest(
        targetSessionId: 'active-session-uuid',
        requestTimestamp: staleTimestamp,
        sessionToken: 'valid-secret-token',
        currentServerTimeMs: nowMs,
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'STALE_TIMESTAMP');

      expect(
        () => guard.enforceValidRequest(
          targetSessionId: 'active-session-uuid',
          requestTimestamp: staleTimestamp,
          sessionToken: 'valid-secret-token',
          currentServerTimeMs: nowMs,
        ),
        throwsA(isA<StaleTimestampException>()),
      );
    });

    test('SessionGuard rejects invalid or missing session token', () {
      final result = guard.validateIncomingRequest(
        targetSessionId: 'active-session-uuid',
        requestTimestamp: nowMs,
        sessionToken: 'wrong-or-expired-token',
      );

      expect(result.isValid, isFalse);
      expect(result.errorCode, 'INVALID_SESSION_TOKEN');

      expect(
        () => guard.enforceValidRequest(
          targetSessionId: 'active-session-uuid',
          requestTimestamp: nowMs,
          sessionToken: 'wrong-or-expired-token',
        ),
        throwsA(isA<InvalidSessionTokenException>()),
      );
    });
  });
}
