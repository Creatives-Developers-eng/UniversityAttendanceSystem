import '../capture/camera_capture_controller.dart';
import '../config/threshold_config.dart';
import '../interfaces/biometric_service.dart';
import '../interfaces/biometric_types.dart';
import '../matching/biometric_matcher.dart';
import '../models/verification_response.dart';
import '../pipeline/verification_pipeline.dart';
import '../processing/landmark_extractor.dart';
import '../quality/liveness_detector.dart';
import '../quality/quality_checker.dart';
import '../repository/secure_template_store.dart';
import '../repository/template_repository.dart';
import '../templates/biometric_template.dart';
import '../templates/template_generator.dart';

/// Concrete implementation of IBiometricService scoped to student attendance verification
class StudentBiometricService implements IBiometricService {
  final ITemplateRepository _repository;
  final VerificationPipeline _pipeline;
  final CameraCaptureController _captureController;
  final QualityChecker _qualityChecker;
  final LivenessDetector _livenessDetector;
  final LandmarkExtractor _landmarkExtractor;
  final TemplateGenerator _templateGenerator;
  final BiometricMatcher _matcher;

  StudentBiometricService({
    ITemplateRepository? repository,
    VerificationPipeline? pipeline,
    CameraCaptureController? captureController,
    QualityChecker? qualityChecker,
    LivenessDetector? livenessDetector,
    LandmarkExtractor? landmarkExtractor,
    TemplateGenerator? templateGenerator,
    BiometricMatcher? matcher,
  })  : _repository = repository ?? SecureTemplateStore(),
        _captureController = captureController ?? CameraCaptureController(),
        _qualityChecker = qualityChecker ?? const QualityChecker(),
        _livenessDetector = livenessDetector ?? const LivenessDetector(),
        _landmarkExtractor = landmarkExtractor ?? const LandmarkExtractor(),
        _templateGenerator = templateGenerator ?? const TemplateGenerator(),
        _matcher = matcher ?? const BiometricMatcher(),
        _pipeline = pipeline ?? VerificationPipeline();

  // ==========================================
  // 1. High-Level Student Operations
  // ==========================================

  /// Verifies a student's biometric identity against their enrolled reference template
  Future<VerificationResponse> verifyStudent({
    required String studentId,
    RawBiometricSample? liveSample,
    int timeoutMs = 3000,
  }) async {
    // 1. Check if student is enrolled
    final refTemplate = await _repository.getTemplateByStudentId(studentId);
    if (refTemplate == null) {
      return VerificationResponse.engineError(
        errorCode: 'STUDENT_NOT_ENROLLED',
        errorMessage: 'لم يتم تسجيل البصمة الحيوية للطالب مسبقاً',
        studentId: studentId,
      );
    }

    // 2. Execute full verification pipeline
    return _pipeline.executeVerification(
      referenceTemplate: refTemplate,
      liveSample: liveSample,
      captureTimeoutMs: timeoutMs,
    );
  }

  /// Enrolls a new student biometric template into the secure repository
  Future<BiometricTemplate> enrollStudent({
    required String studentId,
    required RawBiometricSample sample,
  }) async {
    // 1. Quality evaluation
    final quality = _qualityChecker.evaluateQuality(sample);
    if (!quality.isAcceptable) {
      throw ArgumentError('Enrolled sample has substandard quality: ${quality.rejectionReason}');
    }

    // 2. Extract feature vector
    final vector = _landmarkExtractor.extractFeatureVector(sample);

    // 3. Generate encrypted template
    final templateId = 'tpl-${DateTime.now().millisecondsSinceEpoch}-$studentId';
    final template = _templateGenerator.generateTemplate(
      templateId: templateId,
      studentId: studentId,
      vector: vector,
      qualityScore: quality.qualityScore,
    );

    // 4. Save to secure repository
    await _repository.saveTemplate(template);

    return template;
  }

  /// Checks if a student has an active enrolled template
  Future<bool> isStudentEnrolled(String studentId) async {
    return _repository.hasEnrolledTemplate(studentId);
  }

  // ==========================================
  // 2. IBiometricService Core Protocol Methods
  // ==========================================

  @override
  Future<RawBiometricSample> capture({
    BiometricSensorType sensorType = BiometricSensorType.camera,
    int timeoutMs = 5000,
  }) async {
    final frame = await _captureController.captureSingleFrame(timeoutMs: timeoutMs);
    return frame.toRawSample(sensorType: sensorType);
  }

  @override
  Future<QualityCheckResult> qualityCheck(RawBiometricSample sample) async {
    return _qualityChecker.evaluateQuality(sample);
  }

  @override
  Future<LivenessCheckResult> checkLiveness(RawBiometricSample sample) async {
    return _livenessDetector.evaluateLiveness(currentSample: sample);
  }

  @override
  Future<BiometricTemplate> generateTemplate(RawBiometricSample sample) async {
    final vector = _landmarkExtractor.extractFeatureVector(sample);
    return _templateGenerator.generateTemplate(
      templateId: 'tpl-${DateTime.now().millisecondsSinceEpoch}',
      studentId: 'anon',
      vector: vector,
    );
  }

  @override
  Future<BiometricComparisonResult> compare({
    required BiometricTemplate sourceTemplate,
    required BiometricTemplate referenceTemplate,
  }) async {
    return _matcher.compareTemplates(
      sourceTemplate: sourceTemplate,
      referenceTemplate: referenceTemplate,
    );
  }

  @override
  Future<VerificationResponse> verify({
    required double similarityScore,
    required double configurableThreshold,
    String? studentId,
    int processingDurationMs = 0,
  }) async {
    if (similarityScore >= configurableThreshold) {
      return VerificationResponse.verified(
        similarityScore: similarityScore,
        thresholdUsed: configurableThreshold,
        processingDurationMs: processingDurationMs,
        studentId: studentId,
      );
    } else {
      return VerificationResponse.rejected(
        similarityScore: similarityScore,
        thresholdUsed: configurableThreshold,
        processingDurationMs: processingDurationMs,
        studentId: studentId,
      );
    }
  }

  /// Updates pipeline threshold configuration
  void setThresholdConfig(ThresholdConfig config) {
    _pipeline.updateThreshold(config);
  }
}
