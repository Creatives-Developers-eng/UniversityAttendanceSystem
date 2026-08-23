import 'session_state.dart';

/// Manages the lifecycle of a local attendance session.
/// Enforces valid state transitions according to the official protocol.
class SessionStateMachine {
  LocalSessionState _currentState = LocalSessionState.created;

  /// Returns the current state of the session.
  LocalSessionState get currentState => _currentState;

  /// Attempts to transition the session to [nextState].
  /// Throws a [StateError] if the transition is invalid.
  void transitionTo(LocalSessionState nextState) {
    if (!_isValidTransition(_currentState, nextState)) {
      throw StateError('Invalid state transition from ${_currentState.name} to ${nextState.name}');
    }
    _currentState = nextState;
  }

  /// Validates if transitioning from [current] to [next] is allowed.
  bool _isValidTransition(LocalSessionState current, LocalSessionState next) {
    switch (current) {
      case LocalSessionState.created:
        // From created, we can either start the session or stop it if aborted early.
        return next == LocalSessionState.starting || next == LocalSessionState.stopped;
      case LocalSessionState.starting:
        // From starting, we can successfully transition to running, or fail and stop.
        return next == LocalSessionState.running || next == LocalSessionState.stopped;
      case LocalSessionState.running:
        // From running, we can close normally or stop forcefully.
        return next == LocalSessionState.closing || next == LocalSessionState.stopped;
      case LocalSessionState.closing:
        // From closing, we transition to stopped.
        return next == LocalSessionState.stopped;
      case LocalSessionState.stopped:
        // Stopped is terminal, no outgoing transitions.
        return false;
    }
  }
}
