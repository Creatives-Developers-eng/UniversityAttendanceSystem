import 'biometric_types.dart';

/// الواجهة المنطقية المجردة لمحرك وخدمات التحقق الحيوي المعتمدة في النظام.
///
/// تفصل هذه الواجهة منطق العمليات الحيوية الخمس المعرفة في دستور وبروتوكول المشروع
/// عن أي واجهات مستخدم أو تقنيات هاردوير فرعية، بما يضمن استقلالية الوحدة وقابليتها للترقية.
abstract class BiometricService {
  /// 1. التقاط البيانات الحيوية الخام من المستشعر المعتمد بالجهاز ضمن مهلة زمنية محددة.
  ///
  /// يرمي [BiometricSensorException] في حال عدم توفر المستشعر أو انتهاء المهلة الزمنية.
  Future<RawBiometricSample> capture({
    required BiometricSensorType sensorType,
    Duration timeout = const Duration(seconds: 10),
  });

  /// 2. تقييم مدى جودة ووضوح العينة الحيوية الملتقطة قبل البدء بمعالجة المعالم.
  ///
  /// يرجع [BiometricQualityResult] موضحاً درجة الجودة ومؤشر القبول.
  Future<BiometricQualityResult> qualityCheck(RawBiometricSample sample);

  /// 3. استخراج المعالم الرياضية وتشفيرها لتوليد القالب الحيوي المشفر وحساب بصمته التشفيرية.
  ///
  /// يرمي [BiometricProcessingException] أو [BiometricSecurityException] عند فشل المعالجة أو التشفير.
  Future<BiometricTemplate> generateTemplate({
    required String studentId,
    required RawBiometricSample sample,
  });

  /// 4. مقارنة القالب الحيوي الحالي بالقالب المرجعي وحساب درجة التماثل الرياضية (0.0 إلى 1.0).
  ///
  /// يرمي [BiometricProcessingException] في حال تلف أحد القالبين أو عدم توافق الإصدارات.
  Future<double> compare({
    required BiometricTemplate source,
    required BiometricTemplate reference,
  });

  /// 5. اتخاذ القرار الرسمي للتحقق بمقارنة درجة التماثل مع عتبة القبول الإدارية القابلة للتهيئة.
  ///
  /// يضمن هذا التابع عدم تسجيل غياب الطالب تلقائياً عند عدم المطابقة، بل يرجع حالة غير مؤكدة [BiometricVerificationStatus.unverified]
  /// مع مؤشر تفعيل المسار البديل [reviewRequired = true].
  Future<BiometricVerificationResult> verify({
    required double similarityScore,
    required double configurableThreshold,
    String? studentId,
  });

  /// التحقق من جاهزية وتوفر المستشعر المطلوب على الجهاز الحالي.
  Future<bool> isSensorAvailable(BiometricSensorType sensorType);
}
