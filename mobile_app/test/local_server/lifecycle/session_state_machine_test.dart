import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/lifecycle/session_state.dart';
import '../../../lib/local_server/lifecycle/session_state_machine.dart';

void main() {
  group('SessionStateMachine Tests', () {
    late SessionStateMachine stateMachine;

    setUp(() {
      stateMachine = SessionStateMachine();
    });

    test('Initial state should be created', () {
      expect(stateMachine.currentState, LocalSessionState.created);
    });

    test('Valid full lifecycle transition: created -> starting -> running -> closing -> stopped', () {
      stateMachine.transitionTo(LocalSessionState.starting);
      expect(stateMachine.currentState, LocalSessionState.starting);

      stateMachine.transitionTo(LocalSessionState.running);
      expect(stateMachine.currentState, LocalSessionState.running);

      stateMachine.transitionTo(LocalSessionState.closing);
      expect(stateMachine.currentState, LocalSessionState.closing);

      stateMachine.transitionTo(LocalSessionState.stopped);
      expect(stateMachine.currentState, LocalSessionState.stopped);
    });

    test('Valid early abort transitions to stopped', () {
      stateMachine.transitionTo(LocalSessionState.stopped);
      expect(stateMachine.currentState, LocalSessionState.stopped);
    });

    test('Invalid transition: created -> running directly', () {
      expect(
        () => stateMachine.transitionTo(LocalSessionState.running),
        throwsStateError,
      );
    });

    test('Invalid transition: stopped -> anything (terminal state)', () {
      stateMachine.transitionTo(LocalSessionState.stopped);
      expect(stateMachine.currentState, LocalSessionState.stopped);

      expect(
        () => stateMachine.transitionTo(LocalSessionState.starting),
        throwsStateError,
      );
    });
  });
}
