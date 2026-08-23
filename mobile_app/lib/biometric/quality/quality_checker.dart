import 'dart:math';
import 'dart:typed_data';
import '../interfaces/biometric_types.dart';

/// كائن يمثل القياسات التفصيلية لجودة الصورة
class QualityScore {
  final double sharpness;
  final double illumination;
  final double contrast;
  final double overallScore;
  final bool isAcceptable;
  final String? failureReason;

  const QualityScore({
    required this.sharpness,
    required this.illumination,
    required this.contrast,
    required this.overallScore,
    required this.isAcceptable,
    this.failureReason,
  });

  Map<String, dynamic> toMap() => {
        'sharpness': sharpness,
        'illumination': illumination,
        'contrast': contrast,
        'overall_score': overallScore,
        'is_acceptable': isAcceptable,
        'failure_reason': failureReason,
      };

  @override
  String toString() =>
      'QualityScore(sharpness: ${sharpness.toStringAsFixed(2)}, illumination: ${illumination.toStringAsFixed(2)}, contrast: ${contrast.toStringAsFixed(2)}, overall: ${overallScore.toStringAsFixed(2)}, acceptable: $isAcceptable)';
}

/// إعدادات وعتبات قبول جودة الصورة
class QualityCheckerConfig {
  final double minSharpness;
  final double minIllumination;
  final double maxIllumination;
  final double minContrast;
  final double minOverallScore;

  const QualityCheckerConfig({
    this.minSharpness = 0.25,
    this.minIllumination = 0.18,
    this.maxIllumination = 0.88,
    this.minContrast = 0.18,
    this.minOverallScore = 0.40,
  });
}

/// فاحص جودة الصورة الحيوية (QualityChecker)
///
/// يقوم بحساب مقاييس الحدة (Sharpness)، توازن الإضاءة (Illumination)، والتباين (Contrast)
/// باستخدام خوارزميات معالجة مصفوفات البكسل السريعة موضعياً لاستبعاد العينات غير الصالحة.
class QualityChecker {
  final QualityCheckerConfig config;

  const QualityChecker({this.config = const QualityCheckerConfig()});

  /// تقييم العينة الحيوية الخام وإرجاع [BiometricQualityResult] المعتمد في الواجهة
  BiometricQualityResult evaluateSample(RawBiometricSample sample) {
    if (!sample.hasData) {
      return const BiometricQualityResult(
        isAcceptable: false,
        qualityScore: 0.0,
        message: 'العينة الحيوية فارغة من البيانات',
        diagnosticInfo: {'error': 'EMPTY_SAMPLE'},
      );
    }

    final int? width = sample.metadata['width'] as int?;
    final int? height = sample.metadata['height'] as int?;

    final score = evaluateRaw(sample.sampleData, width: width, height: height);

    return BiometricQualityResult(
      isAcceptable: score.isAcceptable,
      qualityScore: score.overallScore,
      message: score.failureReason ?? 'جودة العينة الحيوية مقبولة ومستوفية للمعايير',
      diagnosticInfo: score.toMap(),
    );
  }

  /// تقييم مصفوفة البايتات وحساب مقاييس الجودة
  QualityScore evaluateRaw(Uint8List bytes, {int? width, int? height}) {
    if (bytes.isEmpty) {
      return const QualityScore(
        sharpness: 0.0,
        illumination: 0.0,
        contrast: 0.0,
        overallScore: 0.0,
        isAcceptable: false,
        failureReason: 'مصفوفة البايتات فارغة',
      );
    }

    final int length = bytes.length;
    double sum = 0;
    double sumSquared = 0;

    for (int i = 0; i < length; i++) {
      final double val = bytes[i].toDouble();
      sum += val;
      sumSquared += val * val;
    }

    // 1. توازن الإضاءة (Illumination Score: 0.0 to 1.0)
    final double mean = sum / length;
    final double illumination = mean / 255.0;

    // 2. التباين (Contrast Score: Standard Deviation normalized)
    final double variance = (sumSquared / length) - (mean * mean);
    final double stdDev = sqrt(max(0.0, variance));
    final double contrast = min(1.0, stdDev / 64.0);

    // 3. حدة الصورة (Sharpness Score via 2D Gradient Differences)
    double gradientSum = 0;
    int sampleCount = 0;
    final int rowStep = (width != null && width > 0) ? width : 1;

    for (int i = 0; i < length - 1; i += 2) {
      // التدرج الأفقي
      final int hDiff = (bytes[i] - bytes[i + 1]).abs();
      // التدرج الرأسي إن وُجد
      final int vDiff = (i + rowStep < length) ? (bytes[i] - bytes[i + rowStep]).abs() : hDiff;
      
      gradientSum += (hDiff + vDiff) / 2.0;
      sampleCount++;
    }

    final double avgGradient = sampleCount > 0 ? (gradientSum / sampleCount) : 0.0;
    final double sharpness = min(1.0, avgGradient / 12.0);

    // 4. الحساب الإجمالي الموزون (Weighted Overall Score)
    final double overallScore = (sharpness * 0.45) + (contrast * 0.35) + (illumination * 0.20);

    // فحص شروط القبول
    String? failureReason;
    bool isAcceptable = true;

    if (sharpness < config.minSharpness) {
      isAcceptable = false;
      failureReason = 'الصورة ضبابية وغير حادة (BLURRY_IMAGE)';
    } else if (illumination < config.minIllumination) {
      isAcceptable = false;
      failureReason = 'إضاءة الصورة ضعيفة جداً ومظلمة (UNDEREXPOSED)';
    } else if (illumination > config.maxIllumination) {
      isAcceptable = false;
      failureReason = 'إضاءة الصورة شديدة السطوع (OVEREXPOSED)';
    } else if (contrast < config.minContrast) {
      isAcceptable = false;
      failureReason = 'تباين الصورة ضعيف والملامح غير واضحة (LOW_CONTRAST)';
    } else if (overallScore < config.minOverallScore) {
      isAcceptable = false;
      failureReason = 'معدل جودة الصورة الإجمالي أقل من الحد الأدنى المقبول';
    }

    return QualityScore(
      sharpness: sharpness,
      illumination: illumination,
      contrast: contrast,
      overallScore: overallScore,
      isAcceptable: isAcceptable,
      failureReason: failureReason,
    );
  }
}
