import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_server/models/local_attendance_response.dart';

void main() {
  group('Task 13: Local Response Contract Tests', () {
    test('LocalAttendanceResponse.accepted factory generates valid SUCCESS response', () {
      final response = LocalAttendanceResponse.accepted(
        requestId: 'req-success-1',
        confirmationSignature: 'hmac-conf-sig-abc',
        message: 'Attendance successfully accepted',
      );

      expect(response.isSuccess, isTrue);
      expect(response.status, 'SUCCESS');
      expect(response.requestState, 'Accepted');
      expect(response.confirmationSignature, 'hmac-conf-sig-abc');
      expect(response.errorCode, isNull);

      final json = response.toJson();
      expect(json['status'], 'SUCCESS');
      expect(json['confirmation_signature'], 'hmac-conf-sig-abc');
    });

    test('LocalAttendanceResponse.rejected factory generates valid REJECTED response', () {
      final response = LocalAttendanceResponse.rejected(
        requestId: 'req-rej-1',
        errorCode: LocalAttendanceErrorCode.studentNotEnrolled,
        message: 'Student is not enrolled in this section',
      );

      expect(response.isSuccess, isFalse);
      expect(response.status, 'REJECTED');
      expect(response.requestState, 'Rejected');
      expect(response.errorCode, 'STUDENT_NOT_ENROLLED');
    });

    test('Specialized rejection factories (duplicate, stale, sessionExpired)', () {
      // 1. Duplicate
      final dup = LocalAttendanceResponse.duplicate(requestId: 'req-dup-1');
      expect(dup.errorCode, LocalAttendanceErrorCode.duplicateAttendance);
      expect(dup.isSuccess, isFalse);

      // 2. Stale
      final stale = LocalAttendanceResponse.stale(requestId: 'req-stale-1', deltaMs: 45000);
      expect(stale.errorCode, LocalAttendanceErrorCode.staleTimestamp);
      expect(stale.message, contains('45000ms'));

      // 3. Expired
      final expired = LocalAttendanceResponse.sessionExpired(requestId: 'req-exp-1');
      expect(expired.errorCode, LocalAttendanceErrorCode.sessionExpired);
    });

    test('JSON serialization round-trip maintains full integrity', () {
      final original = LocalAttendanceResponse.accepted(
        requestId: 'req-json-test',
        confirmationSignature: 'sig-999-xyz',
        timestamp: 1770854400000,
        message: 'Custom attendance confirmed',
      );

      final json = original.toJson();
      final restored = LocalAttendanceResponse.fromJson(json);

      expect(restored.status, original.status);
      expect(restored.requestId, original.requestId);
      expect(restored.requestState, original.requestState);
      expect(restored.timestamp, original.timestamp);
      expect(restored.confirmationSignature, original.confirmationSignature);
      expect(restored.message, original.message);
      expect(restored.isSuccess, isTrue);
    });
  });
}
