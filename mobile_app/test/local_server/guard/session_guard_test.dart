import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/guard/session_guard.dart';
import '../../../lib/local_server/lifecycle/session_state.dart';

void main() {
  group('SessionGuard Tests', () {
    late SessionGuard guard;

    setUp(() {
      guard = SessionGuard();
    });

    test('validateAttendanceAccess should allow running state', () {
      // Should not throw any exception
      expect(
        () => guard.validateAttendanceAccess(LocalSessionState.running),
        returnsNormally,
      );
    });

    test('validateAttendanceAccess should throw SessionExpiredException for created state', () {
      expect(
        () => guard.validateAttendanceAccess(LocalSessionState.created),
        throwsA(isA<SessionExpiredException>()),
      );
    });

    test('validateAttendanceAccess should throw SessionExpiredException for starting state', () {
      expect(
        () => guard.validateAttendanceAccess(LocalSessionState.starting),
        throwsA(isA<SessionExpiredException>()),
      );
    });

    test('validateAttendanceAccess should throw SessionExpiredException for closing state', () {
      expect(
        () => guard.validateAttendanceAccess(LocalSessionState.closing),
        throwsA(isA<SessionExpiredException>()),
      );
    });

    test('validateAttendanceAccess should throw SessionExpiredException for stopped state', () {
      expect(
        () => guard.validateAttendanceAccess(LocalSessionState.stopped),
        throwsA(isA<SessionExpiredException>()),
      );
    });
  });
}
