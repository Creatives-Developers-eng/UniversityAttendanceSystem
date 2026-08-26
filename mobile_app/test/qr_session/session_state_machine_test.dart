import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state.dart';
import 'package:mobile_app/qr_session/lifecycle/session_state_machine.dart';

void main() {
  group('Task 04: Session Lifecycle & State Machine Tests', () {
    late LocalSessionContext sampleContext;

    setUp(() {
      sampleContext = LocalSessionContext(
        sessionId: 'session-1234',
        subjectId: 'subject-database',
        sectionId: 'section-A1',
        delegateId: 'delegate-999',
        createdAt: DateTime.now(),
        mode: 'dynamic_qr',
      );
    });

    test('LocalSessionState enum properties verify correctly', () {
      expect(LocalSessionState.running.canAcceptAttendance, isTrue);
      expect(LocalSessionState.paused.canAcceptAttendance, isFalse);
      expect(LocalSessionState.created.canAcceptAttendance, isFalse);

      expect(LocalSessionState.stopped.isTerminal, isTrue);
      expect(LocalSessionState.failed.isTerminal, isTrue);
      expect(LocalSessionState.running.isTerminal, isFalse);

      expect(LocalSessionState.running.isLive, isTrue);
      expect(LocalSessionState.paused.isLive, isTrue);
      expect(LocalSessionState.stopped.isLive, isFalse);
    });

    test('LocalSessionContext JSON serialization and copyWith', () {
      final json = sampleContext.toJson();
      expect(json['session_id'], 'session-1234');
      expect(json['mode'], 'dynamic_qr');

      final reconstructed = LocalSessionContext.fromJson(json);
      expect(reconstructed.sessionId, 'session-1234');
      expect(reconstructed.subjectId, 'subject-database');

      final updated = sampleContext.copyWith(
        totalAccepted: 15,
        totalRejected: 2,
      );
      expect(updated.totalAccepted, 15);
      expect(updated.totalRejected, 2);
    });

    test('Normal complete session lifecycle progression: CREATED -> STARTING -> RUNNING -> CLOSING -> STOPPED', () async {
      final fsm = SessionStateMachine(initialContext: sampleContext);
      final List<LocalSessionState> emittedStates = [];
      fsm.stateStream.listen(emittedStates.add);

      expect(fsm.currentState, LocalSessionState.created);
      expect(fsm.canAcceptAttendance, isFalse);

      // Start session
      await fsm.start();
      expect(fsm.currentState, LocalSessionState.running);
      expect(fsm.canAcceptAttendance, isTrue);
      expect(fsm.context?.startedAt, isNotNull);

      // Record attendances
      fsm.recordAcceptedAttendance();
      fsm.recordAcceptedAttendance();
      fsm.recordRejectedAttendance();
      expect(fsm.context?.totalAccepted, 2);
      expect(fsm.context?.totalRejected, 1);

      // Close session
      await fsm.close();
      expect(fsm.currentState, LocalSessionState.stopped);
      expect(fsm.canAcceptAttendance, isFalse);
      expect(fsm.context?.closedAt, isNotNull);

      fsm.dispose();
    });

    test('Session pause and resume transitions', () async {
      final fsm = SessionStateMachine(initialContext: sampleContext);
      await fsm.start();
      expect(fsm.currentState, LocalSessionState.running);

      fsm.pause();
      expect(fsm.currentState, LocalSessionState.paused);
      expect(fsm.canAcceptAttendance, isFalse);

      fsm.resume();
      expect(fsm.currentState, LocalSessionState.running);
      expect(fsm.canAcceptAttendance, isTrue);

      fsm.dispose();
    });

    test('SessionStateMachine rejects illegal transitions with InvalidStateTransitionException', () async {
      final fsm = SessionStateMachine(initialContext: sampleContext);

      // Cannot pause from created
      expect(() => fsm.pause(), throwsA(isA<InvalidStateTransitionException>()));

      // Cannot resume from created
      expect(() => fsm.resume(), throwsA(isA<InvalidStateTransitionException>()));

      await fsm.start();

      // Cannot start already running session
      expect(() async => await fsm.start(), throwsA(isA<InvalidStateTransitionException>()));

      await fsm.close();

      // Cannot resume stopped session
      expect(() => fsm.resume(), throwsA(isA<InvalidStateTransitionException>()));

      fsm.dispose();
    });

    test('SessionStateMachine handles failure and resets properly', () async {
      final fsm = SessionStateMachine(initialContext: sampleContext);
      await fsm.start();

      fsm.fail('Network adapter disconnected unexpectedly');
      expect(fsm.currentState, LocalSessionState.failed);
      expect(fsm.failureReason, 'Network adapter disconnected unexpectedly');
      expect(fsm.canAcceptAttendance, isFalse);

      // Reset
      fsm.reset();
      expect(fsm.currentState, LocalSessionState.created);
      expect(fsm.failureReason, isNull);

      fsm.dispose();
    });
  });
}
