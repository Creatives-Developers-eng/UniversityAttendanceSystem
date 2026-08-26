import 'dart:typed_data';
import '../config/threshold_config.dart';
import '../interfaces/biometric_types.dart';
import '../models/verification_response.dart';
import '../services/student_biometric_service.dart';
import '../templates/biometric_template.dart';

/// Unified Integration Facade providing high-level clean API for Awab (Student Mobile App)
/// and Mohammed Al-Aydarous (Local Server direct biometric mode)
class BiometricFacade {
  static final BiometricFacade _instance = BiometricFacade._internal();
  factory BiometricFacade() => _instance;
  BiometricFacade._internal() : _service = StudentBiometricService();

  final StudentBiometricService _service;

  /// Verifies a student's face/iris live during classroom attendance
  Future<VerificationResponse> verifyLiveStudent({
    required String studentId,
    RawBiometricSample? liveSample,
    int timeoutMs = 3000,
  }) async {
    return _service.verifyStudent(
      studentId: studentId,
      liveSample: liveSample,
      timeoutMs: timeoutMs,
    );
  }

  /// Captures a live frame and checks if it belongs to the given student
  Future<VerificationResponse> captureAndVerifyStudent({
    required String studentId,
    int timeoutMs = 3000,
  }) async {
    final sample = await _service.capture(timeoutMs: timeoutMs);
    return _service.verifyStudent(
      studentId: studentId,
      liveSample: sample,
      timeoutMs: timeoutMs,
    );
  }

  /// Enrolls a student's biometric baseline during initial registration
  Future<BiometricTemplate> enrollStudent({
    required String studentId,
    required RawBiometricSample sample,
  }) async {
    return _service.enrollStudent(
      studentId: studentId,
      sample: sample,
    );
  }

  /// Helper to enroll from raw byte buffer
  Future<BiometricTemplate> enrollFromBytes({
    required String studentId,
    required Uint8List bytes,
    required int width,
    required int height,
  }) async {
    final sample = RawBiometricSample(
      rawBytes: bytes,
      width: width,
      height: height,
      sensorType: BiometricSensorType.camera,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    return _service.enrollStudent(
      studentId: studentId,
      sample: sample,
    );
  }

  /// Checks if a student is already enrolled with an active biometric template
  Future<bool> isStudentEnrolled(String studentId) async {
    return _service.isStudentEnrolled(studentId);
  }

  /// Changes the active acceptance threshold level (lenient, balanced, strict)
  void setSecurityLevel(BiometricSecurityLevel level) {
    switch (level) {
      case BiometricSecurityLevel.lenient:
        _service.setThresholdConfig(ThresholdConfig.lenient());
        break;
      case BiometricSecurityLevel.balanced:
        _service.setThresholdConfig(ThresholdConfig.balanced());
        break;
      case BiometricSecurityLevel.strict:
        _service.setThresholdConfig(ThresholdConfig.strict());
        break;
      case BiometricSecurityLevel.custom:
        break;
    }
  }

  /// Sets a custom threshold floating value
  void setCustomThreshold(double value) {
    _service.setThresholdConfig(ThresholdConfig.custom(value));
  }
}
