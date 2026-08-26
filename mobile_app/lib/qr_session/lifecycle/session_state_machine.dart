import 'dart:async';
import 'session_state.dart';

/// Exception thrown when attempting an invalid or illegal state transition
class InvalidStateTransitionException implements Exception {
  final LocalSessionState fromState;
  final LocalSessionState toState;
  final String? reason;

  const InvalidStateTransitionException({
    required this.fromState,
    required this.toState,
    this.reason,
  });

  @override
  String toString() =>
      'InvalidStateTransitionException: Cannot transition from ${fromState.name} to ${toState.name}'
      '${reason != null ? ' ($reason)' : ''}';
}

/// Finite State Machine (FSM) controlling the local attendance session lifecycle
class SessionStateMachine {
  LocalSessionState _currentState = LocalSessionState.created;
  LocalSessionContext? _context;
  String? _failureReason;

  final StreamController<LocalSessionState> _stateController =
      StreamController<LocalSessionState>.broadcast();

  SessionStateMachine({LocalSessionContext? initialContext})
      : _context = initialContext;

  /// Current lifecycle state
  LocalSessionState get currentState => _currentState;

  /// Stream of state changes
  Stream<LocalSessionState> get stateStream => _stateController.stream;

  /// Current session context
  LocalSessionContext? get context => _context;

  /// Failure reason if state is [LocalSessionState.failed]
  String? get failureReason => _failureReason;

  /// Whether current state allows processing attendance
  bool get canAcceptAttendance => _currentState.canAcceptAttendance;

  /// Initializes or updates session context
  void setContext(LocalSessionContext context) {
    _context = context;
  }

  /// Increments accepted attendance counter
  void recordAcceptedAttendance() {
    if (_context != null) {
      _context = _context!.copyWith(
        totalAccepted: _context!.totalAccepted + 1,
      );
    }
  }

  /// Increments rejected attendance counter
  void recordRejectedAttendance() {
    if (_context != null) {
      _context = _context!.copyWith(
        totalRejected: _context!.totalRejected + 1,
      );
    }
  }

  /// Starts the session: CREATED -> STARTING -> RUNNING
  Future<void> start() async {
    _ensureTransition(LocalSessionState.starting);
    _setState(LocalSessionState.starting);

    if (_context != null) {
      _context = _context!.copyWith(startedAt: DateTime.now());
    }

    _setState(LocalSessionState.running);
  }

  /// Pauses the running session: RUNNING -> PAUSED
  void pause() {
    _ensureTransition(LocalSessionState.paused);
    _setState(LocalSessionState.paused);
  }

  /// Resumes the paused session: PAUSED -> RUNNING
  void resume() {
    _ensureTransition(LocalSessionState.running);
    _setState(LocalSessionState.running);
  }

  /// Closes the session gracefully: RUNNING/PAUSED -> CLOSING -> STOPPED
  Future<void> close() async {
    _ensureTransition(LocalSessionState.closing);
    _setState(LocalSessionState.closing);

    if (_context != null) {
      _context = _context!.copyWith(closedAt: DateTime.now());
    }

    _setState(LocalSessionState.stopped);
  }

  /// Forces the session into failed state
  void fail(String reason) {
    if (_currentState.isTerminal) {
      throw InvalidStateTransitionException(
        fromState: _currentState,
        toState: LocalSessionState.failed,
        reason: 'Session is already in terminal state',
      );
    }
    _failureReason = reason;
    _setState(LocalSessionState.failed);
  }

  /// Resets the FSM back to CREATED
  void reset({LocalSessionContext? newContext}) {
    if (!_currentState.isTerminal && _currentState != LocalSessionState.created) {
      throw InvalidStateTransitionException(
        fromState: _currentState,
        toState: LocalSessionState.created,
        reason: 'Must stop or fail session before resetting',
      );
    }
    _context = newContext;
    _failureReason = null;
    _setState(LocalSessionState.created);
  }

  void _ensureTransition(LocalSessionState target) {
    final valid = _isValidTransition(_currentState, target);
    if (!valid) {
      throw InvalidStateTransitionException(
        fromState: _currentState,
        toState: target,
      );
    }
  }

  bool _isValidTransition(LocalSessionState from, LocalSessionState to) {
    switch (from) {
      case LocalSessionState.created:
        return to == LocalSessionState.starting || to == LocalSessionState.failed;
      case LocalSessionState.starting:
        return to == LocalSessionState.running || to == LocalSessionState.failed;
      case LocalSessionState.running:
        return to == LocalSessionState.paused ||
            to == LocalSessionState.closing ||
            to == LocalSessionState.failed;
      case LocalSessionState.paused:
        return to == LocalSessionState.running ||
            to == LocalSessionState.closing ||
            to == LocalSessionState.failed;
      case LocalSessionState.closing:
        return to == LocalSessionState.stopped || to == LocalSessionState.failed;
      case LocalSessionState.stopped:
      case LocalSessionState.failed:
        return to == LocalSessionState.created; // via reset()
    }
  }

  void _setState(LocalSessionState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  void dispose() {
    _stateController.close();
  }
}
