/// Biometric verification status codes aligned with BIOMETRIC_PROTOCOL.md
///
/// These statuses represent the official outcome of a biometric verification attempt.
/// CRITICAL: REJECTED/ENGINE_ERROR must NEVER trigger automatic absence —
/// the student must be redirected to QR attendance or PendingVerification (Constitution §17-18).
enum BiometricStatus {
  /// Biometric identity confirmed: similarity_score >= configurable_threshold
  verified,

  /// Biometric identity not confirmed: similarity_score < configurable_threshold
  rejected,

  /// Requires manual review by the teacher (PendingVerification state)
  review,

  /// Captured sample quality is insufficient for processing
  lowQuality,

  /// Internal engine error (sensor failure, template corruption, etc.)
  engineError,
}

/// Extension providing display names and protocol-level codes
extension BiometricStatusExtension on BiometricStatus {
  String get code {
    switch (this) {
      case BiometricStatus.verified:
        return 'VERIFIED';
      case BiometricStatus.rejected:
        return 'REJECTED';
      case BiometricStatus.review:
        return 'REVIEW';
      case BiometricStatus.lowQuality:
        return 'LOW_QUALITY';
      case BiometricStatus.engineError:
        return 'ENGINE_ERROR';
    }
  }

  String get arabicLabel {
    switch (this) {
      case BiometricStatus.verified:
        return 'تم التحقق بنجاح';
      case BiometricStatus.rejected:
        return 'لم يتم التحقق';
      case BiometricStatus.review:
        return 'بانتظار المراجعة اليدوية';
      case BiometricStatus.lowQuality:
        return 'جودة العينة غير كافية';
      case BiometricStatus.engineError:
        return 'خطأ في محرك التحقق';
    }
  }

  /// Whether this status allows attendance to be recorded
  bool get isAttendanceAllowed => this == BiometricStatus.verified;

  /// Whether this status requires teacher intervention
  bool get requiresManualReview =>
      this == BiometricStatus.review ||
      this == BiometricStatus.rejected ||
      this == BiometricStatus.engineError;

  static BiometricStatus fromCode(String code) {
    switch (code) {
      case 'VERIFIED':
        return BiometricStatus.verified;
      case 'REJECTED':
        return BiometricStatus.rejected;
      case 'REVIEW':
        return BiometricStatus.review;
      case 'LOW_QUALITY':
        return BiometricStatus.lowQuality;
      case 'ENGINE_ERROR':
        return BiometricStatus.engineError;
      default:
        return BiometricStatus.engineError;
    }
  }
}
