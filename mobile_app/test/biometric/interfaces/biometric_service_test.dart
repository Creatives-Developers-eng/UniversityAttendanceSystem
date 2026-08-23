import 'dart:typed_data';
import '../../../lib/biometric/interfaces/biometric_types.dart';
import '../../../lib/biometric/interfaces/biometric_service.dart';

/// محاكي لاختبار واجهة BiometricService والتحقق من التزام العقد
class MockBiometricService implements BiometricService {
  bool sensorAvailable = true;
  double defaultSimilarity = 0.88;
  BiometricQualityResult? mockQualityResult;

  @override
  Future<RawBiometricSample> capture({
    required BiometricSensorType sensorType,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    if (!sensorAvailable) {
      throw const BiometricSensorException(
        'المستشعر غير متاح حالياً',
        code: 'SENSOR_NOT_AVAILABLE',
      );
    }
    return RawBiometricSample(
      sampleData: Uint8List.fromList([0x01, 0x02, 0x03, 0x04]),
      sensorType: sensorType,
      timestamp: DateTime.utc(2026, 8, 23, 12, 0, 0),
    );
  }

  @override
  Future<BiometricQualityResult> qualityCheck(RawBiometricSample sample) async {
    if (mockQualityResult != null) return mockQualityResult!;
    if (sample.sampleData.length < 4) {
      return const BiometricQualityResult(
        isAcceptable: false,
        qualityScore: 0.35,
        message: 'جودة العينة الحيوية منخفضة جداً',
      );
    }
    return const BiometricQualityResult(
      isAcceptable: true,
      qualityScore: 0.95,
      message: 'جودة العينة ممتازة',
    );
  }

  @override
  Future<BiometricTemplate> generateTemplate({
    required String studentId,
    required RawBiometricSample sample,
  }) async {
    if (sample.sampleData.isEmpty) {
      throw const BiometricProcessingException(
        'تعذر استخراج المعالم من عينة فارغة',
        code: 'FEATURE_EXTRACTION_FAILED',
      );
    }
    return BiometricTemplate(
      id: 'template-uuid-1234',
      studentId: studentId,
      templateHash: 'sha256-hash-sample-1234',
      encryptedTemplateData: 'aes-gcm-encrypted-vector-payload',
      createdAt: DateTime.utc(2026, 8, 23, 12, 0, 0),
      version: '1.0.0',
    );
  }

  @override
  Future<double> compare({
    required BiometricTemplate source,
    required BiometricTemplate reference,
  }) async {
    if (source.templateHash.isEmpty || reference.templateHash.isEmpty) {
      throw const BiometricProcessingException(
        'القالب الحيوي تالف',
        code: 'CORRUPTED_TEMPLATE',
      );
    }
    return defaultSimilarity;
  }

  @override
  Future<BiometricVerificationResult> verify({
    required double similarityScore,
    required double configurableThreshold,
    String? studentId,
  }) async {
    if (similarityScore >= configurableThreshold) {
      return BiometricVerificationResult.verified(
        studentId: studentId ?? 'unknown',
        similarityScore: similarityScore,
        configurableThreshold: configurableThreshold,
      );
    } else {
      return BiometricVerificationResult.unverified(
        studentId: studentId,
        similarityScore: similarityScore,
        configurableThreshold: configurableThreshold,
      );
    }
  }

  @override
  Future<bool> isSensorAvailable(BiometricSensorType sensorType) async {
    return sensorAvailable;
  }
}

// دوال توكيد واختبار مدمجة وخفيفة لضمان التشغيل المستقل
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

  print('بدء تشغيل اختبارات الوحدة لواجهة ونماذج BiometricService...');

  // 1. اختبار كائن RawBiometricSample
  final sample1 = RawBiometricSample(
    sampleData: Uint8List.fromList([10, 20, 30]),
    sensorType: BiometricSensorType.fingerprint,
    timestamp: DateTime.utc(2026, 8, 23),
  );
  final sample2 = RawBiometricSample(
    sampleData: Uint8List.fromList([10, 20, 30]),
    sensorType: BiometricSensorType.fingerprint,
    timestamp: DateTime.utc(2026, 8, 23),
  );
  assertTrue(sample1.hasData, 'sample1.hasData');
  assertEquals(sample1.byteLength, 3, 'sample1.byteLength');
  assertEquals(sample1, sample2, 'sample1 == sample2');
  assertEquals(sample1.hashCode, sample2.hashCode, 'sample hash code');
  passedTests++;

  // 2. اختبار BiometricQualityResult
  const quality = BiometricQualityResult(
    isAcceptable: true,
    qualityScore: 0.92,
    message: 'عينة مقبولة',
  );
  assertTrue(quality.isAcceptable, 'quality.isAcceptable');
  assertEquals(quality.qualityScore, 0.92, 'quality.qualityScore');
  passedTests++;

  // 3. اختبار BiometricTemplate ومطابقة DDL
  final template = BiometricTemplate(
    id: 'tpl-001',
    studentId: 'std-555',
    templateHash: 'hash-abc-123',
    encryptedTemplateData: 'enc-data-xyz',
    createdAt: DateTime.utc(2026, 8, 23, 10, 0, 0),
    version: '1.0.0',
  );
  final map = template.toMap();
  assertEquals(map['id'], 'tpl-001', 'template id');
  assertEquals(map['student_id'], 'std-555', 'template student_id');
  assertEquals(map['template_hash'], 'hash-abc-123', 'template hash');
  assertEquals(map['encrypted_template_data'], 'enc-data-xyz', 'template encrypted data');
  final restored = BiometricTemplate.fromMap(map);
  assertEquals(restored, template, 'template restoration');
  passedTests++;

  // 4. اختبار BiometricVerificationResult.verified
  final verifiedResult = BiometricVerificationResult.verified(
    studentId: 'std-100',
    similarityScore: 0.94,
    configurableThreshold: 0.85,
  );
  assertEquals(verifiedResult.status, BiometricVerificationStatus.verified, 'verified status');
  assertTrue(verifiedResult.isVerified, 'verified isVerified');
  assertTrue(!verifiedResult.reviewRequired, 'verified reviewRequired is false');
  assertEquals(verifiedResult.similarityScore, 0.94, 'verified score');
  passedTests++;

  // 5. اختبار BiometricVerificationResult.unverified (المسار البديل وحظر الغياب التلقائي)
  final unverifiedResult = BiometricVerificationResult.unverified(
    studentId: 'std-100',
    similarityScore: 0.72,
    configurableThreshold: 0.85,
  );
  assertEquals(unverifiedResult.status, BiometricVerificationStatus.unverified, 'unverified status');
  assertTrue(!unverifiedResult.isVerified, 'unverified isVerified is false');
  assertTrue(unverifiedResult.reviewRequired, 'unverified reviewRequired is true');
  assertTrue(unverifiedResult.message.contains('رمز QR البديل'), 'unverified fallback message');
  passedTests++;

  // 6. اختبار الاستثناءات المخصصة
  const sensorEx = BiometricSensorException('فشل المستشعر', code: 'SENSOR_OFFLINE');
  const qualityEx = BiometricQualityException('جودة منخفضة');
  const processEx = BiometricProcessingException('خطأ معالجة');
  const secEx = BiometricSecurityException('خطأ تشفير');
  const threshEx = ThresholdNotConfiguredException();

  final dynamic sensorExDyn = sensorEx;
  final dynamic qualityExDyn = qualityEx;
  final dynamic processExDyn = processEx;
  final dynamic secExDyn = secEx;
  final dynamic threshExDyn = threshEx;

  assertTrue(sensorExDyn is BiometricException, 'sensorEx is BiometricException');
  assertTrue(qualityExDyn is BiometricException, 'qualityEx is BiometricException');
  assertTrue(processExDyn is BiometricException, 'processEx is BiometricException');
  assertTrue(secExDyn is BiometricException, 'secEx is BiometricException');
  assertTrue(threshExDyn is BiometricException, 'threshEx is BiometricException');
  assertEquals(sensorEx.code, 'SENSOR_OFFLINE', 'sensorEx code');
  assertEquals(threshEx.code, 'THRESHOLD_NOT_CONFIGURED', 'threshEx code');
  passedTests++;

  // 7. اختبار دورة العمل الكاملة عبر BiometricService (Success Path)
  final service = MockBiometricService();
  final isAvailable = await service.isSensorAvailable(BiometricSensorType.face);
  assertTrue(isAvailable, 'sensor availability');

  final sample = await service.capture(sensorType: BiometricSensorType.face);
  assertTrue(sample.hasData, 'sample capture data');

  final qualityCheck = await service.qualityCheck(sample);
  assertTrue(qualityCheck.isAcceptable, 'sample quality check');

  final genTemplate = await service.generateTemplate(
    studentId: 'std-2026',
    sample: sample,
  );
  assertEquals(genTemplate.studentId, 'std-2026', 'template studentId');
  assertTrue(genTemplate.templateHash.isNotEmpty, 'template hash not empty');

  final similarity = await service.compare(
    source: genTemplate,
    reference: genTemplate,
  );
  assertEquals(similarity, 0.88, 'compare similarity');

  final decision = await service.verify(
    similarityScore: similarity,
    configurableThreshold: 0.80,
    studentId: 'std-2026',
  );
  assertTrue(decision.isVerified, 'verification decision verified');
  assertEquals(decision.status, BiometricVerificationStatus.verified, 'decision status');
  assertTrue(!decision.reviewRequired, 'decision reviewRequired false');
  passedTests++;

  // 8. اختبار سلوك المسار البديل عند عدم تجاوز العتبة
  final unverifiedDecision = await service.verify(
    similarityScore: similarity,
    configurableThreshold: 0.95,
    studentId: 'std-2026',
  );
  assertTrue(!unverifiedDecision.isVerified, 'unverified decision false');
  assertEquals(unverifiedDecision.status, BiometricVerificationStatus.unverified, 'unverified status');
  assertTrue(unverifiedDecision.reviewRequired, 'unverified decision reviewRequired true');
  passedTests++;

  // 9. اختبار الاستثناء عند عدم توفر المستشعر
  service.sensorAvailable = false;
  bool sensorExceptionThrown = false;
  try {
    await service.capture(sensorType: BiometricSensorType.fingerprint);
  } on BiometricSensorException {
    sensorExceptionThrown = true;
  }
  assertTrue(sensorExceptionThrown, 'sensorExceptionThrown on unavailable sensor');
  passedTests++;

  print('==================================================');
  print('جميع اختبارات الوحدة ($passedTests اختبارات) اجتازت بنجاح بنسبة 100%!');
  print('==================================================');
}
