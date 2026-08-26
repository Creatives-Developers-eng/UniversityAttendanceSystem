import 'dart:async';

/// Biometric Scan Type Classification
enum BiometricType {
  fingerprint,
  faceRecognition,
  iris,
}

/// Result of a Biometric Scan Operation
class BiometricScanResult {
  final bool isSuccessful;
  final String? studentId;
  final String? studentNumber;
  final BiometricType biometricType;
  final double confidenceScore;
  final String? errorMessage;
  final DateTime scannedAt;
  final String? rawTemplateHash;

  const BiometricScanResult({
    required this.isSuccessful,
    this.studentId,
    this.studentNumber,
    required this.biometricType,
    this.confidenceScore = 0.0,
    this.errorMessage,
    required this.scannedAt,
    this.rawTemplateHash,
  });

  Map<String, dynamic> toJson() {
    return {
      'is_successful': isSuccessful,
      'student_id': studentId,
      'student_number': studentNumber,
      'biometric_type': biometricType.name,
      'confidence_score': confidenceScore,
      'error_message': errorMessage,
      'scanned_at': scannedAt.toIso8601String(),
      'raw_template_hash': rawTemplateHash,
    };
  }
}

/// Abstract Integration Contract for Biometric Engine (Owner: Mohammed Al-Awadi)
///
/// This adapter defines the interface boundary between the Mobile App (Owab)
/// and the Biometric Engine module (Mohammed Al-Awadi). The actual implementation
/// resides in `mobile_app/lib/biometric/` which is owned by Al-Awadi.
abstract class IBiometricIntegrationAdapter {
  /// Check if biometric hardware is available and initialized
  Future<bool> isAvailable();

  /// Initialize biometric engine and load enrolled templates
  Future<void> initialize();

  /// Perform a biometric scan and return identification result
  Future<BiometricScanResult> scan({BiometricType type = BiometricType.fingerprint});

  /// Get count of enrolled biometric templates for current session
  Future<int> getEnrolledCount();

  /// Dispose biometric engine resources
  Future<void> dispose();
}

/// Mock Biometric Adapter for Development & Testing (No Hardware Dependency)
class MockBiometricAdapter implements IBiometricIntegrationAdapter {
  bool _initialized = false;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> initialize() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _initialized = true;
  }

  @override
  Future<BiometricScanResult> scan({BiometricType type = BiometricType.fingerprint}) async {
    if (!_initialized) {
      return BiometricScanResult(
        isSuccessful: false,
        biometricType: type,
        errorMessage: 'محرك البصمة غير مهيأ. يرجى تهيئة المحرك أولاً.',
        scannedAt: DateTime.now(),
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 100));

    return BiometricScanResult(
      isSuccessful: true,
      studentId: 'mock-std-001',
      studentNumber: '44101001',
      biometricType: type,
      confidenceScore: 0.97,
      scannedAt: DateTime.now(),
      rawTemplateHash: 'MOCK_HASH_SHA256_FINGERPRINT',
    );
  }

  @override
  Future<int> getEnrolledCount() async => 45;

  @override
  Future<void> dispose() async {
    _initialized = false;
  }
}
