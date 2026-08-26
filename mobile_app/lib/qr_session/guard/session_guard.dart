import '../lifecycle/session_state.dart';
import '../lifecycle/session_state_machine.dart';

/// Exception thrown when attendance request is made to an inactive session
class SessionInactiveException implements Exception {
  final LocalSessionState currentState;
  final String message;

  const SessionInactiveException(
    this.currentState, [
    this.message = 'Session is not actively accepting attendance requests',
  ]);

  @override
  String toString() => 'SessionInactiveException: $message (Current State: ${currentState.name})';
}

/// Exception thrown when session has expired
class SessionExpiredException implements Exception {
  final String sessionId;
  final String message;

  const SessionExpiredException(
    this.sessionId, [
    this.message = 'The attendance session has expired',
  ]);

  @override
  String toString() => 'SessionExpiredException: $message (Session ID: $sessionId)';
}

/// Exception thrown when requested session ID does not match active session ID
class SessionMismatchException implements Exception {
  final String expectedSessionId;
  final String actualSessionId;

  const SessionMismatchException({
    required this.expectedSessionId,
    required this.actualSessionId,
  });

  @override
  String toString() =>
      'SessionMismatchException: Requested sessionId ($actualSessionId) does not match active session ($expectedSessionId)';
}

/// Exception thrown when request timestamp is stale (> 30 seconds old or far in future)
class StaleTimestampException implements Exception {
  final int requestTimestamp;
  final int serverTimestamp;
  final int deltaMs;

  const StaleTimestampException({
    required this.requestTimestamp,
    required this.serverTimestamp,
    required this.deltaMs,
  });

  @override
  String toString() =>
      'StaleTimestampException: Request timestamp ($requestTimestamp) is out of sync with server ($serverTimestamp, delta: ${deltaMs}ms)';
}

/// Exception thrown when session token is invalid or missing
class InvalidSessionTokenException implements Exception {
  final String message;

  const InvalidSessionTokenException([
    this.message = 'Invalid or missing session token',
  ]);

  @override
  String toString() => 'InvalidSessionTokenException: $message';
}

/// Immutable validation result
class SessionGuardResult {
  final bool isValid;
  final String? errorCode;
  final String? errorMessage;

  const SessionGuardResult.valid()
      : isValid = true,
        errorCode = null,
        errorMessage = null;

  const SessionGuardResult.invalid({
    required this.errorCode,
    required this.errorMessage,
  }) : isValid = false;
}

/// Guard protecting local server from unauthorized, stale, or out-of-session attendance submissions
class SessionGuard {
  final SessionStateMachine _stateMachine;
  final int maxStaleDeltaMs;
  final Duration maxSessionDuration;
  final String? expectedSessionToken;

  SessionGuard({
    required SessionStateMachine stateMachine,
    this.maxStaleDeltaMs = 30000, // 30 seconds according to LOCAL_SERVER_PROTOCOL.md
    this.maxSessionDuration = const Duration(hours: 2),
    this.expectedSessionToken,
  }) : _stateMachine = stateMachine;

  /// Checks whether the local server session is currently running and accepting attendance
  bool isSessionActiveAndAccepting() {
    return _stateMachine.canAcceptAttendance;
  }

  /// Evaluates whether an incoming attendance request is valid without throwing exceptions
  SessionGuardResult validateIncomingRequest({
    required String targetSessionId,
    required int requestTimestamp,
    String? sessionToken,
    int? currentServerTimeMs,
  }) {
    // 1. Check Session State
    if (!_stateMachine.canAcceptAttendance) {
      return SessionGuardResult.invalid(
        errorCode: 'SESSION_NOT_ACTIVE',
        errorMessage: 'Session is currently in state ${_stateMachine.currentState.name}',
      );
    }

    final activeContext = _stateMachine.context;
    if (activeContext == null) {
      return const SessionGuardResult.invalid(
        errorCode: 'NO_ACTIVE_SESSION',
        errorMessage: 'No active session context found on local server',
      );
    }

    // 2. Check Session ID matching
    if (targetSessionId != activeContext.sessionId) {
      return const SessionGuardResult.invalid(
        errorCode: 'SESSION_MISMATCH',
        errorMessage: 'Target session ID does not match active session',
      );
    }

    // 3. Check Session Expiration
    if (activeContext.startedAt != null) {
      final now = DateTime.now();
      if (now.difference(activeContext.startedAt!) > maxSessionDuration) {
        return const SessionGuardResult.invalid(
          errorCode: 'SESSION_EXPIRED',
          errorMessage: 'Session duration exceeded maximum limit',
        );
      }
    }

    // 4. Check Stale Timestamp (Replay Attack Prevention)
    final serverTime = currentServerTimeMs ?? DateTime.now().millisecondsSinceEpoch;
    final delta = (serverTime - requestTimestamp).abs();
    if (delta > maxStaleDeltaMs) {
      return SessionGuardResult.invalid(
        errorCode: 'STALE_TIMESTAMP',
        errorMessage: 'Request timestamp is stale (delta: ${delta}ms > max: ${maxStaleDeltaMs}ms)',
      );
    }

    // 5. Check Session Token if configured
    if (expectedSessionToken != null && expectedSessionToken != sessionToken) {
      return const SessionGuardResult.invalid(
        errorCode: 'INVALID_SESSION_TOKEN',
        errorMessage: 'Session authentication token mismatch',
      );
    }

    return const SessionGuardResult.valid();
  }

  /// Enforces validation and throws corresponding typed exception on failure
  void enforceValidRequest({
    required String targetSessionId,
    required int requestTimestamp,
    String? sessionToken,
    int? currentServerTimeMs,
  }) {
    // 1. State check
    if (!_stateMachine.canAcceptAttendance) {
      throw SessionInactiveException(_stateMachine.currentState);
    }

    final activeContext = _stateMachine.context;
    if (activeContext == null) {
      throw const SessionInactiveException(LocalSessionState.created, 'No active session');
    }

    // 2. ID match
    if (targetSessionId != activeContext.sessionId) {
      throw SessionMismatchException(
        expectedSessionId: activeContext.sessionId,
        actualSessionId: targetSessionId,
      );
    }

    // 3. Expiration
    if (activeContext.startedAt != null) {
      final now = DateTime.now();
      if (now.difference(activeContext.startedAt!) > maxSessionDuration) {
        throw SessionExpiredException(activeContext.sessionId);
      }
    }

    // 4. Stale timestamp
    final serverTime = currentServerTimeMs ?? DateTime.now().millisecondsSinceEpoch;
    final delta = (serverTime - requestTimestamp).abs();
    if (delta > maxStaleDeltaMs) {
      throw StaleTimestampException(
        requestTimestamp: requestTimestamp,
        serverTimestamp: serverTime,
        deltaMs: delta,
      );
    }

    // 5. Token check
    if (expectedSessionToken != null && expectedSessionToken != sessionToken) {
      throw const InvalidSessionTokenException();
    }
  }
}
