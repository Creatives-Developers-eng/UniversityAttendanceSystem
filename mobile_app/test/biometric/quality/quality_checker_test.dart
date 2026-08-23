import 'dart:typed_data';
import '../../../lib/biometric/interfaces/biometric_types.dart';
import '../../../lib/biometric/quality/quality_checker.dart';
import '../../../lib/biometric/quality/liveness_detector.dart';

void assertTrue(bool condition, String testName) {
  if (!condition) {
    throw Exception('فشل الاختبار: $testName - الشرط ليس true');
  }
}

void assertEquals(dynamic actual, dynamic expected, String testName) {
  if (actual != expected) {
    throw Exception('فشل الاختبار: $testName - المتوقع: $expected لكن الفعلي: $actual');
  }
}

Future<void> main() async {
  int passedTests = 0;
  print('بدء تشغيل اختبارات الوحدة لفحص جودة الصورة والحيوية (Quality & Liveness Check)...');

  // ==========================================
  // 1. اختبار الصورة الواضحة عالية الجودة
  // ==========================================
  final checker = QualityChecker();

  // توليد مصفوفة بكسلات ذات تباين وحدة وإضاءة متوازنة (نمط ثنائي الأبعاد عالي الوضوح)
  final goodBytes = Uint8List(640 * 480);
  for (int y = 0; y < 480; y++) {
    for (int x = 0; x < 640; x++) {
      final int index = (y * 640) + x;
      goodBytes[index] = (((x ~/ 2) + (y ~/ 2)) % 2 == 0) ? 90 : 160;
    }
  }

  final goodSample = RawBiometricSample(
    sampleData: goodBytes,
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now(),
    metadata: {'width': 640, 'height': 480},
  );

  final goodResult = checker.evaluateSample(goodSample);
  assertTrue(goodResult.isAcceptable, 'goodResult isAcceptable');
  assertTrue(goodResult.qualityScore >= 0.40, 'goodResult qualityScore >= 0.40');
  assertEquals(goodResult.diagnosticInfo['failure_reason'], null, 'no failure reason');
  passedTests++;

  // ==========================================
  // 2. اختبار الصورة الضبابية وغير الحادة (Blurry Image)
  // ==========================================
  final blurryBytes = Uint8List(640 * 480);
  blurryBytes.fillRange(0, blurryBytes.length, 128); // قيمة ثابتة دون أي تدرج أو حواف

  final blurryScore = checker.evaluateRaw(blurryBytes, width: 640, height: 480);
  assertTrue(!blurryScore.isAcceptable, 'blurryScore isAcceptable is false');
  assertTrue(
    blurryScore.failureReason?.contains('ضبابية') ?? false,
    'blurry failure reason contains ضبابية',
  );
  passedTests++;

  // ==========================================
  // 3. اختبار الصورة المظلمة (Underexposed)
  // ==========================================
  final darkBytes = Uint8List(640 * 480);
  for (int i = 0; i < darkBytes.length; i++) {
    darkBytes[i] = (i % 2 == 0) ? 5 : 15; // متوسط إضاءة ~10 / 255 = ~0.04
  }

  final darkScore = checker.evaluateRaw(darkBytes, width: 640, height: 480);
  assertTrue(!darkScore.isAcceptable, 'darkScore isAcceptable is false');
  assertTrue(
    darkScore.failureReason?.contains('مظلمة') ?? false,
    'dark failure reason contains مظلمة',
  );
  passedTests++;

  // ==========================================
  // 4. اختبار الصورة شديدة السطوع (Overexposed)
  // ==========================================
  final brightBytes = Uint8List(640 * 480);
  for (int i = 0; i < brightBytes.length; i++) {
    brightBytes[i] = (i % 2 == 0) ? 240 : 255; // متوسط إضاءة ~247 / 255 = ~0.97
  }

  final brightScore = checker.evaluateRaw(brightBytes, width: 640, height: 480);
  assertTrue(!brightScore.isAcceptable, 'brightScore isAcceptable is false');
  assertTrue(
    brightScore.failureReason?.contains('السطوع') ?? false,
    'bright failure reason contains السطوع',
  );
  passedTests++;

  // ==========================================
  // 5. اختبار العينة الفارغة
  // ==========================================
  final emptySample = RawBiometricSample(
    sampleData: Uint8List(0),
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now(),
  );

  final emptyResult = checker.evaluateSample(emptySample);
  assertTrue(!emptyResult.isAcceptable, 'emptyResult isAcceptable is false');
  assertEquals(emptyResult.qualityScore, 0.0, 'emptyResult score is 0.0');
  passedTests++;

  // ==========================================
  // 6. اختبار كاشف الحيوية لكشف التزييف بالصور الثابتة (Static Photo Spoof)
  // ==========================================
  const livenessDetector = LivenessDetector();

  final frameA = RawBiometricSample(
    sampleData: Uint8List.fromList([50, 100, 150, 200, 50, 100, 150, 200]),
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now(),
  );
  final frameB = RawBiometricSample(
    sampleData: Uint8List.fromList([50, 100, 150, 200, 50, 100, 150, 200]), // متطابق 100%
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now().add(const Duration(milliseconds: 100)),
  );

  final staticSpoofResult = livenessDetector.checkSequenceMotion([frameA, frameB]);
  assertTrue(!staticSpoofResult.isLive, 'staticSpoofResult isLive is false');
  assertEquals(staticSpoofResult.status, LivenessStatus.spoofDetected, 'static spoof detected');
  assertTrue(
    staticSpoofResult.message.contains('صورة ثابتة'),
    'message contains صورة ثابتة',
  );
  passedTests++;

  // ==========================================
  // 7. اختبار تأكيد الحيوية بحركة طبيعية دقيقة (Natural Micro-motion)
  // ==========================================
  final liveFrame1 = RawBiometricSample(
    sampleData: Uint8List.fromList([50, 100, 150, 200, 80, 120, 160, 210]),
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now(),
  );
  final liveFrame2 = RawBiometricSample(
    sampleData: Uint8List.fromList([52, 103, 149, 198, 81, 122, 158, 208]), // تغيرات حيوية طبيعية
    sensorType: BiometricSensorType.face,
    timestamp: DateTime.now().add(const Duration(milliseconds: 100)),
  );

  final liveResult = livenessDetector.checkSequenceMotion([liveFrame1, liveFrame2]);
  assertTrue(liveResult.isLive, 'liveResult isLive is true');
  assertEquals(liveResult.status, LivenessStatus.liveConfirmed, 'liveConfirmed status');
  assertTrue(liveResult.confidence >= 0.70, 'liveResult confidence >= 0.70');
  passedTests++;

  // ==========================================
  // 8. اختبار فحص نسيج الإطار الفردي (طبيعي ومزيف)
  // ==========================================
  final naturalTextureBytes = Uint8List(1000);
  for (int i = 0; i < naturalTextureBytes.length; i++) {
    naturalTextureBytes[i] = (100 + ((i * 13) % 60)); // تباين نسيجي دقيق وطبيعي
  }
  final textureResult = livenessDetector.checkTextureSpoof(naturalTextureBytes);
  assertTrue(textureResult.isLive, 'natural texture isLive is true');
  assertEquals(textureResult.status, LivenessStatus.liveConfirmed, 'natural texture status');

  final flatTextureBytes = Uint8List(1000);
  flatTextureBytes.fillRange(0, 1000, 120); // نسيج مسطح عديم التردد
  final spoofTextureResult = livenessDetector.checkTextureSpoof(flatTextureBytes);
  assertTrue(!spoofTextureResult.isLive, 'flat texture isLive is false');
  assertEquals(spoofTextureResult.status, LivenessStatus.spoofDetected, 'flat texture spoof detected');
  passedTests++;

  print('==================================================');
  print('جميع اختبارات الوحدة لفحص الجودة والحيوية ($passedTests اختبارات) اجتازت بنجاح بنسبة 100%!');
  print('==================================================');
}
