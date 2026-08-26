import '../capture/camera_capture_controller.dart';
import '../config/threshold_config.dart';
import '../interfaces/biometric_types.dart';
import '../matching/biometric_matcher.dart';
import '../models/verification_response.dart';
import '../processing/landmark_extractor.dart';
import '../quality/liveness_detector.dart';
import '../quality/quality_checker.dart';
import '../templates/biometric_template.dart';
import '../templates/template_generator.dart';

/// End-to-end Verification Pipeline coordinating capture, quality check,
/// liveness detection, feature extraction, matching, and threshold decision
class VerificationPipeline {
  final CameraCaptureController captureController;
  final QualityChecker qualityChecker;
  final LivenessDetector livenessDetector;
  final LandmarkExtractor landmarkExtractor;
  final TemplateGenerator templateGenerator;
  final BiometricMatcher matcher;
  ThresholdConfig thresholdConfig;

  VerificationPipeline({
    CameraCaptureController? captureController,
    QualityChecker? qualityChecker,
    LivenessDetector? livenessDetector,
    LandmarkExtractor? landmarkExtractor,
    TemplateGenerator? templateGenerator,
    BiometricMatcher? matcher,
    ThresholdConfig? thresholdConfig,
  })  : captureController = captureController ?? CameraCaptureController(),
        qualityChecker = qualityChecker ?? const QualityChecker(),
        livenessDetector = livenessDetector ?? const LivenessDetector(),
        landmarkExtractor = landmarkExtractor ?? const LandmarkExtractor(),
        templateGenerator = templateGenerator ?? const TemplateGenerator(),
        matcher = matcher ?? const BiometricMatcher(),
        thresholdConfig = thresholdConfig ?? ThresholdConfig.balanced();

  /// Executes the complete verification pipeline against an enrolled reference template
  Future<VerificationResponse> executeVerification({
    required BiometricTemplate referenceTemplate,
    RawBiometricSample? liveSample,
    int captureTimeoutMs = 3000,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      // Step 1: Capture or use provided live sample
      final sample = liveSample ?? (await captureController.captureSingleFrame(timeoutMs: captureTimeoutMs)).toRawSample();

      // Step 2: Evaluate Sample Quality
      final qualityResult = qualityChecker.evaluateQuality(sample);
      if (!qualityResult.isAcceptable) {
        stopwatch.stop();
        return VerificationResponse.lowQuality(
          errorCode: qualityResult.rejectionReason ?? 'LOW_QUALITY_SAMPLE',
          errorMessage: 'جودة الصورة غير كافية للتحقق: ${qualityResult.rejectionReason}',
          studentId: referenceTemplate.studentId,
        );
      }

      // Step 3: Evaluate Liveness (Anti-Spoofing)
      final livenessResult = livenessDetector.evaluateLiveness(currentSample: sample);
      if (!livenessResult.isLive) {
        stopwatch.stop();
        return VerificationResponse.engineError(
          errorCode: 'LIVENESS_CHECK_FAILED',
          errorMessage: 'فشل اختبار الحيوية (اشتباه صورة مطبوعة أو شاشة)',
          studentId: referenceTemplate.studentId,
        );
      }

      // Step 4: Extract Facial Landmarks & Numerical Feature Vector
      final liveVector = landmarkExtractor.extractFeatureVector(sample);

      // Step 5: Execute 1:1 Matching against Reference Template
      final comparison = matcher.compareVectorToTemplate(
        sourceVector: liveVector,
        referenceTemplate: referenceTemplate,
      );

      final score = comparison.similarityScore;
      stopwatch.stop();
      final durationMs = stopwatch.elapsedMilliseconds;

      // Step 6: Evaluate Decision against Configurable Threshold
      if (thresholdConfig.isVerified(score)) {
        return VerificationResponse.verified(
          similarityScore: score,
          thresholdUsed: thresholdConfig.thresholdValue,
          processingDurationMs: durationMs,
          studentId: referenceTemplate.studentId,
        );
      } else if (thresholdConfig.isEligibleForManualReview(score)) {
        return VerificationResponse.review(
          similarityScore: score,
          thresholdUsed: thresholdConfig.thresholdValue,
          processingDurationMs: durationMs,
          studentId: referenceTemplate.studentId,
        );
      } else {
        return VerificationResponse.rejected(
          similarityScore: score,
          thresholdUsed: thresholdConfig.thresholdValue,
          processingDurationMs: durationMs,
          studentId: referenceTemplate.studentId,
        );
      }
    } catch (e) {
      stopwatch.stop();
      return VerificationResponse.engineError(
        errorCode: 'PIPELINE_EXECUTION_EXCEPTION',
        errorMessage: e.toString(),
        studentId: referenceTemplate.studentId,
      );
    }
  }

  /// Updates active threshold configuration
  void updateThreshold(ThresholdConfig newConfig) {
    thresholdConfig = newConfig;
  }
}
