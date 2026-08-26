import 'biometric_status.dart';

/// Immutable result of a biometric verification attempt.
///
/// Contains the verification outcome, similarity score, timing metadata,
/// and whether manual review by the teacher is required.
class VerificationResponse {
  /// The verification status code
  final BiometricStatus status;

  /// Similarity score between captured and reference templates (0.0 to 1.0)
  final double similarityScore;

  /// The configurable threshold used for this verification
  final double thresholdUsed;

  /// Whether manual review by the teacher is required
  final bool reviewRequired;

  /// Timestamp of the verification attempt
  final DateTime timestamp;

  /// Total processing duration in milliseconds
  final int processingDurationMs;

  /// Student ID being verified (if applicable)
  final String? studentId;

  /// Optional error code for ENGINE_ERROR or LOW_QUALITY states
  final String? errorCode;

  /// Optional human-readable error message
  final String? errorMessage;

  const VerificationResponse({
    required this.status,
    required this.similarityScore,
    required this.thresholdUsed,
    required this.reviewRequired,
    required this.timestamp,
    required this.processingDurationMs,
    this.studentId,
    this.errorCode,
    this.errorMessage,
  });

  /// Whether the student identity was verified successfully
  bool get isVerified => status == BiometricStatus.verified;

  /// Factory for a successful verification
  factory VerificationResponse.verified({
    required double similarityScore,
    required double thresholdUsed,
    required int processingDurationMs,
    String? studentId,
  }) {
    return VerificationResponse(
      status: BiometricStatus.verified,
      similarityScore: similarityScore,
      thresholdUsed: thresholdUsed,
      reviewRequired: false,
      timestamp: DateTime.now(),
      processingDurationMs: processingDurationMs,
      studentId: studentId,
    );
  }

  /// Factory for a rejected verification — redirects to QR or PendingVerification
  factory VerificationResponse.rejected({
    required double similarityScore,
    required double thresholdUsed,
    required int processingDurationMs,
    String? studentId,
  }) {
    return VerificationResponse(
      status: BiometricStatus.rejected,
      similarityScore: similarityScore,
      thresholdUsed: thresholdUsed,
      reviewRequired: true,
      timestamp: DateTime.now(),
      processingDurationMs: processingDurationMs,
      studentId: studentId,
    );
  }

  /// Factory for low quality sample
  factory VerificationResponse.lowQuality({
    required String errorCode,
    String? errorMessage,
    String? studentId,
  }) {
    return VerificationResponse(
      status: BiometricStatus.lowQuality,
      similarityScore: 0.0,
      thresholdUsed: 0.0,
      reviewRequired: false,
      timestamp: DateTime.now(),
      processingDurationMs: 0,
      studentId: studentId,
      errorCode: errorCode,
      errorMessage: errorMessage,
    );
  }

  /// Factory for engine error
  factory VerificationResponse.engineError({
    required String errorCode,
    String? errorMessage,
    String? studentId,
  }) {
    return VerificationResponse(
      status: BiometricStatus.engineError,
      similarityScore: 0.0,
      thresholdUsed: 0.0,
      reviewRequired: true,
      timestamp: DateTime.now(),
      processingDurationMs: 0,
      studentId: studentId,
      errorCode: errorCode,
      errorMessage: errorMessage,
    );
  }

  /// Factory for manual review needed
  factory VerificationResponse.review({
    required double similarityScore,
    required double thresholdUsed,
    required int processingDurationMs,
    String? studentId,
  }) {
    return VerificationResponse(
      status: BiometricStatus.review,
      similarityScore: similarityScore,
      thresholdUsed: thresholdUsed,
      reviewRequired: true,
      timestamp: DateTime.now(),
      processingDurationMs: processingDurationMs,
      studentId: studentId,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status.code,
        'similarity_score': similarityScore,
        'threshold_used': thresholdUsed,
        'review_required': reviewRequired,
        'timestamp': timestamp.toIso8601String(),
        'processing_duration_ms': processingDurationMs,
        if (studentId != null) 'student_id': studentId,
        if (errorCode != null) 'error_code': errorCode,
        if (errorMessage != null) 'error_message': errorMessage,
      };

  @override
  String toString() =>
      'VerificationResponse(${status.code}, score: $similarityScore, threshold: $thresholdUsed, review: $reviewRequired)';
}
