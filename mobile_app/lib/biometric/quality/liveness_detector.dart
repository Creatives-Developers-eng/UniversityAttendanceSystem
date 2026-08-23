import 'dart:math';
import 'dart:typed_data';
import '../interfaces/biometric_types.dart';

/// حالات فحص الحيوية ومقاومة التزييف
enum LivenessStatus {
  liveConfirmed,
  spoofDetected,
  motionInsufficient,
  lowQualityFrame,
  processingError,
}

/// كائن نتيجة فحص الحيوية
class LivenessResult {
  final bool isLive;
  final double confidence;
  final LivenessStatus status;
  final String message;
  final Map<String, dynamic> diagnostics;

  const LivenessResult({
    required this.isLive,
    required this.confidence,
    required this.status,
    required this.message,
    this.diagnostics = const {},
  });

  @override
  String toString() =>
      'LivenessResult(isLive: $isLive, confidence: ${confidence.toStringAsFixed(2)}, status: $status, message: $message)';
}

/// كاشف الحيوية ومقاومة التزييف الموضعي (LivenessDetector)
///
/// يقوم بالتحقق من حيوية العينة واكتشاف محاولات التزييف عبر الصور المطبوعة أو شاشات الهواتف (Anti-Spoofing)
/// من خلال تحليل نسيج الصورة وتدرجات الحركات الدقيقة الطبيعية (Micro-motion & Texture Analysis).
class LivenessDetector {
  final double minConfidenceThreshold;

  const LivenessDetector({this.minConfidenceThreshold = 0.70});

  /// فحص نسيج الإطار المنفرد لكشف الشاشات والورق المطبوع
  LivenessResult checkTextureSpoof(Uint8List bytes) {
    if (bytes.length < 16) {
      return const LivenessResult(
        isLive: false,
        confidence: 0.0,
        status: LivenessStatus.lowQualityFrame,
        message: 'حجم الإطار غير كافٍ لتحليل النسيج',
      );
    }

    // حساب التغيرات الدقيقة عالية التردد في النسيج (High Frequency Texture Variance)
    double highFreqVar = 0.0;
    int samples = 0;
    for (int i = 0; i < bytes.length - 2; i += 2) {
      final double diff = (bytes[i] - bytes[i + 1]).abs().toDouble();
      highFreqVar += diff;
      samples++;
    }

    final double avgHighFreq = samples > 0 ? (highFreqVar / samples) : 0.0;
    final double textureScore = min(1.0, avgHighFreq / 10.0);

    // إذا كان النسيج مسطحاً بشكل مفرط ومصطنع
    if (textureScore < 0.05) {
      return LivenessResult(
        isLive: false,
        confidence: 0.85,
        status: LivenessStatus.spoofDetected,
        message: 'تم اكتشاف محاولة تزييف: صورة شاشة أو ورق مطبوع (TEXTURE_SPOOF_DETECTED)',
        diagnostics: {'texture_score': textureScore},
      );
    }

    return LivenessResult(
      isLive: true,
      confidence: max(0.70, textureScore),
      status: LivenessStatus.liveConfirmed,
      message: 'نسيج الصورة طبيعي وحي',
      diagnostics: {'texture_score': textureScore},
    );
  }

  /// فحص التغير الحركي الدقيق الطبيعي بين سلسلة من الإطارات الحيوية (Micro-motion Analysis)
  LivenessResult checkSequenceMotion(List<RawBiometricSample> frames) {
    if (frames.isEmpty) {
      return const LivenessResult(
        isLive: false,
        confidence: 0.0,
        status: LivenessStatus.lowQualityFrame,
        message: 'لا توجد إطارات كافية لفحص الحركة',
      );
    }

    if (frames.length == 1) {
      // إطار منفرد: الاعتماد على فحص النسيج
      return checkTextureSpoof(frames.first.sampleData);
    }

    // فحص الفروقات الزمنية بين الإطارات المتتالية
    double totalDiff = 0;
    int comparisons = 0;

    for (int f = 0; f < frames.length - 1; f++) {
      final b1 = frames[f].sampleData;
      final b2 = frames[f + 1].sampleData;
      final minLen = min(b1.length, b2.length);

      if (minLen == 0) continue;

      double frameDiff = 0;
      for (int i = 0; i < minLen; i += 4) {
        frameDiff += (b1[i] - b2[i]).abs();
      }
      totalDiff += frameDiff / (minLen / 4);
      comparisons++;
    }

    final double avgDiff = comparisons > 0 ? (totalDiff / comparisons) : 0.0;

    // حالة 1: تجميد وتطابق تام 100% بين الإطارات (Static Image Injection Spoof)
    if (avgDiff == 0.0) {
      return const LivenessResult(
        isLive: false,
        confidence: 0.95,
        status: LivenessStatus.spoofDetected,
        message: 'تم اكتشاف تزييف: صورة ثابتة مطبوعة تم حقنها (STATIC_PHOTO_SPOOF)',
        diagnostics: {'motion_diff': 0.0},
      );
    }

    // حالة 2: حركة مفرطة غير طبيعية
    if (avgDiff > 80.0) {
      return LivenessResult(
        isLive: false,
        confidence: 0.40,
        status: LivenessStatus.motionInsufficient,
        message: 'حركة الرأس أو الهاتف سريعة جداً، يرجى التثبيت (EXCESSIVE_MOTION)',
        diagnostics: {'motion_diff': avgDiff},
      );
    }

    // حالة 3: حركة حيوية طبيعية دقيقة
    final double confidence = min(1.0, 0.70 + (avgDiff / 50.0));
    return LivenessResult(
      isLive: true,
      confidence: confidence,
      status: LivenessStatus.liveConfirmed,
      message: 'تم تأكيد حيوية العينة بنجاح',
      diagnostics: {'motion_diff': avgDiff},
    );
  }
}
