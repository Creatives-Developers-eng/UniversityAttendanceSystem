import '../lifecycle/session_state.dart';

/// Exception thrown when attendance is attempted on a non-running session.
class SessionExpiredException implements Exception {
  final String message;
  
  SessionExpiredException([this.message = 'Session is not active or has expired.']);

  @override
  String toString() => 'SessionExpiredException: $message';
}

/// Guard to validate if the current session state allows attendance requests.
class SessionGuard {
  /// Validates the given [currentState].
  /// Does nothing if the state is [LocalSessionState.running].
  /// Throws a [SessionExpiredException] otherwise.
  void validateAttendanceAccess(LocalSessionState currentState) {
    if (currentState != LocalSessionState.running) {
      throw SessionExpiredException(
        'Cannot accept attendance. Current session state is ${currentState.name}.'
      );
    }
  }
}
