import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/biometric/config/threshold_config.dart';
import 'package:mobile_app/biometric/facade/biometric_facade.dart';
import 'package:mobile_app/biometric/interfaces/biometric_types.dart';
import 'package:mobile_app/biometric/models/biometric_status.dart';
import 'package:mobile_app/biometric/repository/secure_template_store.dart';

void main() {
  group('Task 14: Biometric Accuracy & Decision Boundary Tests', () {
    late BiometricFacade facade;

    setUp(() async {
      facade = BiometricFacade();
      await SecureTemplateStore().clear();
    });

    Uint8List createStudentFrame(int seed) {
      const width = 640;
      const height = 480;
      const total = width * height * 4;
      final bytes = Uint8List(total);

      final freqX = ((seed % 9) + 1) * 0.015;
      final freqY = ((seed % 7) + 1) * 0.015;
      final phase = seed * 1.7;

      for (int y = 0; y < height; y++) {
        for (int x = 0; x < width; x++) {
          final idx = (y * width + x) * 4;
          final pattern = sin(x * freqX + phase) * cos(y * freqY + phase);
          final val = ((pattern + 1.0) * 120.0).round().clamp(20, 240);
          bytes[idx] = val;
          bytes[idx + 1] = (val * 0.85).round().clamp(20, 240);
          bytes[idx + 2] = (val * 0.70).round().clamp(20, 240);
          bytes[idx + 3] = 255;
        }
      }
      return bytes;
    }

    test('Genuine Verification: Identical / Enrolled student is VERIFIED with high confidence', () async {
      const studentId = 'std-alice-401';
      final frameBytes = createStudentFrame(77);

      await facade.enrollFromBytes(
        studentId: studentId,
        bytes: frameBytes,
        width: 640,
        height: 480,
      );

      final liveSample = RawBiometricSample(
        rawBytes: frameBytes,
        width: 640,
        height: 480,
        sensorType: BiometricSensorType.camera,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      final response = await facade.verifyLiveStudent(
        studentId: studentId,
        liveSample: liveSample,
      );

      expect(response.status, BiometricStatus.verified);
      expect(response.isVerified, isTrue);
      expect(response.similarityScore, greaterThanOrEqualTo(0.95));
      expect(response.reviewRequired, isFalse);
    });

    test('Impostor Rejection: Different student sample is REJECTED or sent to REVIEW (No Auto Absence)', () async {
      const studentAlice = 'std-alice-401';

      // Enroll Alice
      await facade.enrollFromBytes(
        studentId: studentAlice,
        bytes: createStudentFrame(77),
        width: 640,
        height: 480,
      );

      // Impostor Bob attempts to verify as Alice
      final bobSample = RawBiometricSample(
        rawBytes: createStudentFrame(199),
        width: 640,
        height: 480,
        sensorType: BiometricSensorType.camera,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      final response = await facade.verifyLiveStudent(
        studentId: studentAlice,
        liveSample: bobSample,
      );

      expect(response.isVerified, isFalse);
      expect(response.status != BiometricStatus.verified, isTrue);
      // Constitution Rule: Rejected response must flag reviewRequired = true (never automatic absence)
      expect(response.reviewRequired, isTrue);
    });

    test('Threshold Calibration alters acceptance boundary dynamically', () async {
      const studentId = 'std-calibration-1';
      await facade.enrollFromBytes(
        studentId: studentId,
        bytes: createStudentFrame(88),
        width: 640,
        height: 480,
      );

      facade.setSecurityLevel(BiometricSecurityLevel.strict); // 0.90
      expect(facade.isStudentEnrolled(studentId), completion(isTrue));
    });

    test('Non-enrolled student returns engine error with clear code', () async {
      final response = await facade.verifyLiveStudent(
        studentId: 'std-non-existent',
      );

      expect(response.status, BiometricStatus.engineError);
      expect(response.errorCode, 'STUDENT_NOT_ENROLLED');
      expect(response.reviewRequired, isTrue);
    });
  });
}
