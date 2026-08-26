import '../models/verification_response.dart';
import '../templates/biometric_template.dart';
import 'biometric_types.dart';

/// Abstract governing interface for the Biometric Subsystem
/// as defined in BIOMETRIC_PROTOCOL.md (§1.1 to §1.5)
///
/// Implements strict architectural isolation: The internal biometric engine
/// is decoupled from UI, network, and database layers behind this interface.
abstract class IBiometricService {
  /// 1.1 Capture raw biometric sample from hardware sensor
  Future<RawBiometricSample> capture({
    BiometricSensorType sensorType = BiometricSensorType.camera,
    int timeoutMs = 5000,
  });

  /// 1.2 Check quality, focus, and illumination of the raw sample
  Future<QualityCheckResult> qualityCheck(RawBiometricSample sample);

  /// 1.3 Check liveness and anti-spoofing characteristics
  Future<LivenessCheckResult> checkLiveness(RawBiometricSample sample);

  /// 1.4 Extract biometric landmarks and generate non-reversible encrypted template
  Future<BiometricTemplate> generateTemplate(RawBiometricSample sample);

  /// 1.5 Compare two biometric templates and compute similarity score
  Future<BiometricComparisonResult> compare({
    required BiometricTemplate sourceTemplate,
    required BiometricTemplate referenceTemplate,
  });

  /// 1.6 Evaluate verification decision against configurable threshold
  /// (Strict rule: failure NEVER triggers automatic absence)
  Future<VerificationResponse> verify({
    required double similarityScore,
    required double configurableThreshold,
    String? studentId,
    int processingDurationMs = 0,
  });
}
