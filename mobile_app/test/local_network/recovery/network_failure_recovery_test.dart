import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../lib/local_network/recovery/network_failure_recovery.dart';
import '../../../lib/local_network/recovery/queue_snapshot.dart';
import '../../../lib/local_server/client/local_attendance_request.dart';

void main() {
  group('NetworkFailureRecovery Tests', () {
    late NetworkFailureRecovery recovery;
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      recovery = NetworkFailureRecovery(prefs);
    });

    test('saveSnapshot and loadSnapshot successfully', () async {
      final request1 = LocalAttendanceRequest(
        requestId: 'req_1',
        sessionId: 'sess_1',
        studentId: 'stud_1',
        deviceIdentifier: 'dev_1',
        nonce: 'nonce_1',
        timestamp: 1000,
        attendanceMethod: 'QR',
        biometricHash: 'bio_hash_1',
      );

      final snapshot = QueueSnapshot(
        pendingRequests: [request1],
        timestamp: 2000,
      );

      await recovery.saveSnapshot(snapshot);

      final loadedSnapshot = await recovery.loadSnapshot();

      expect(loadedSnapshot, isNotNull);
      expect(loadedSnapshot!.timestamp, 2000);
      expect(loadedSnapshot.pendingRequests.length, 1);
      
      final loadedRequest = loadedSnapshot.pendingRequests.first;
      expect(loadedRequest.requestId, 'req_1');
      expect(loadedRequest.sessionId, 'sess_1');
      expect(loadedRequest.studentId, 'stud_1');
      expect(loadedRequest.deviceIdentifier, 'dev_1');
      expect(loadedRequest.nonce, 'nonce_1');
      expect(loadedRequest.timestamp, 1000);
      expect(loadedRequest.attendanceMethod, 'QR');
      expect(loadedRequest.biometricHash, 'bio_hash_1');
    });

    test('loadSnapshot returns null if no snapshot saved', () async {
      final loadedSnapshot = await recovery.loadSnapshot();
      expect(loadedSnapshot, isNull);
    });

    test('clearSnapshot removes saved snapshot', () async {
      final snapshot = QueueSnapshot(
        pendingRequests: [],
        timestamp: 3000,
      );

      await recovery.saveSnapshot(snapshot);
      expect(await recovery.loadSnapshot(), isNotNull);

      await recovery.clearSnapshot();
      expect(await recovery.loadSnapshot(), isNull);
    });
    
    test('loadSnapshot handles corrupted data gracefully', () async {
      await prefs.setString(NetworkFailureRecovery(prefs).toString(), 'invalid_json_str'); // wait, use explicit key
      await prefs.setString('com.university_attendance.queue_snapshot', '{ invalid json }');
      
      final loadedSnapshot = await recovery.loadSnapshot();
      expect(loadedSnapshot, isNull);
    });
  });
}
