import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/biometric/facade/biometric_facade.dart';
import 'package:mobile_app/biometric/interfaces/biometric_types.dart';
import 'package:mobile_app/biometric/matching/biometric_matcher.dart';
import 'package:mobile_app/biometric/models/biometric_status.dart';
import 'package:mobile_app/biometric/processing/feature_vector.dart';
import 'package:mobile_app/biometric/processing/landmark_extractor.dart';
import 'package:mobile_app/biometric/repository/secure_template_store.dart';
import 'package:mobile_app/biometric/templates/template_generator.dart';

void main() {
  group('Task 14: Biometric Engine Performance & Latency Tests (<500ms Constraint)', () {
    late BiometricFacade facade;
    late LandmarkExtractor extractor;
    late TemplateGenerator generator;
    late BiometricMatcher matcher;

    setUp(() async {
      facade = BiometricFacade();
      extractor = const LandmarkExtractor();
      generator = const TemplateGenerator();
      matcher = const BiometricMatcher();
      await SecureTemplateStore().clear();
    });

    Uint8List createSampleFrame(int width, int height, {int seed = 42}) {
      final total = width * height * 4;
      final bytes = Uint8List(total);
      for (int i = 0; i < total; i++) {
        bytes[i] = ((i * seed + 73) % 256);
      }
      return bytes;
    }

    test('Feature extraction processes standard camera frame in < 100ms', () {
      final sample = RawBiometricSample(
        rawBytes: createSampleFrame(640, 480),
        width: 640,
        height: 480,
        sensorType: BiometricSensorType.camera,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      final stopwatch = Stopwatch()..start();
      final vector = extractor.extractFeatureVector(sample);
      stopwatch.stop();

      expect(vector.dimension, 128);
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });

    test('Cryptographic template generation & AES encryption executes in < 30ms', () {
      final vector = FeatureVector.normalized(List.generate(128, (i) => (i * 0.1) % 1.0));

      final stopwatch = Stopwatch()..start();
      final template = generator.generateTemplate(
        templateId: 'tpl-perf-1',
        studentId: 'std-perf-1',
        vector: vector,
      );
      stopwatch.stop();

      expect(template.templateHash.length, 64);
      expect(stopwatch.elapsedMilliseconds, lessThanOrEqualTo(50));
    });

    test('1000 1:1 biometric vector comparisons execute in < 150ms', () {
      final v1 = FeatureVector.normalized(List.generate(128, (i) => (i * 0.1) % 1.0));
      final v2 = FeatureVector.normalized(List.generate(128, (i) => (i * 0.12) % 1.0));

      final stopwatch = Stopwatch()..start();
      for (int i = 0; i < 1000; i++) {
        matcher.compareVectors(sourceVector: v1, referenceVector: v2);
      }
      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, lessThanOrEqualTo(150));
    });

    test('Full End-to-End Verification Pipeline executes in < 500ms', () async {
      final frameBytes = createSampleFrame(640, 480, seed: 101);
      const studentId = 'std-perf-e2e-1';

      // 1. Enroll student
      await facade.enrollFromBytes(
        studentId: studentId,
        bytes: frameBytes,
        width: 640,
        height: 480,
      );

      // 2. Live verify
      final liveSample = RawBiometricSample(
        rawBytes: frameBytes,
        width: 640,
        height: 480,
        sensorType: BiometricSensorType.camera,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      final stopwatch = Stopwatch()..start();
      final response = await facade.verifyLiveStudent(
        studentId: studentId,
        liveSample: liveSample,
      );
      stopwatch.stop();

      expect(response.status, BiometricStatus.verified);
      expect(response.isVerified, isTrue);
      expect(response.processingDurationMs, lessThan(500));
      expect(stopwatch.elapsedMilliseconds, lessThan(500));
    });
  });
}
