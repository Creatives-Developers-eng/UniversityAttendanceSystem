import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/models/local_attendance_response.dart';

void main() {
  group('LocalAttendanceResponse Tests', () {
    test('success factory creates correct object and toMap produces expected JSON', () {
      final response = LocalAttendanceResponse.success(
        requestId: 'req_123',
        timestamp: 1600000000000,
        confirmationSignature: 'sig_abc',
      );

      expect(response.status, ResponseStatus.SUCCESS);
      expect(response.requestId, 'req_123');
      expect(response.requestState, 'Accepted');
      expect(response.timestamp, 1600000000000);
      expect(response.confirmationSignature, 'sig_abc');
      expect(response.errorCode, isNull);

      final map = response.toMap();
      expect(map['status'], 'SUCCESS');
      expect(map['request_id'], 'req_123');
      expect(map['request_state'], 'Accepted');
      expect(map['timestamp'], 1600000000000);
      expect(map['confirmation_signature'], 'sig_abc');
      expect(map.containsKey('error_code'), isFalse);
    });

    test('error factory creates correct object and toMap produces expected JSON', () {
      final response = LocalAttendanceResponse.error(
        requestId: 'req_456',
        timestamp: 1600000000001,
        errorCode: ErrorCode.DUPLICATE_ATTENDANCE,
      );

      expect(response.status, ResponseStatus.REJECTED);
      expect(response.requestId, 'req_456');
      expect(response.requestState, 'Rejected');
      expect(response.timestamp, 1600000000001);
      expect(response.errorCode, ErrorCode.DUPLICATE_ATTENDANCE);
      expect(response.confirmationSignature, isNull);

      final map = response.toMap();
      expect(map['status'], 'REJECTED');
      expect(map['request_id'], 'req_456');
      expect(map['request_state'], 'Rejected');
      expect(map['timestamp'], 1600000000001);
      expect(map['error_code'], 'DUPLICATE_ATTENDANCE');
      expect(map.containsKey('confirmation_signature'), isFalse);
    });
  });
}
