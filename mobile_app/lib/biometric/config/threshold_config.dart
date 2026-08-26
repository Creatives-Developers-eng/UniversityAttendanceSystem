/// Security preset for biometric threshold matching
enum BiometricSecurityLevel {
  /// Higher False Accept Rate tolerance, lower False Reject Rate (Convenience-oriented)
  lenient,

  /// Standard recommended threshold balancing security and usability
  balanced,

  /// High-security threshold minimizing False Accepts (Exam/High-stakes attendance)
  strict,

  /// Custom manually specified threshold value
  custom,
}

/// Dynamically configurable threshold configuration for biometric acceptance decisions
/// Aligned with BIOMETRIC_PROTOCOL.md (§2 - Configurable Threshold Policy)
class ThresholdConfig {
  static const double defaultBalancedThreshold = 0.80;
  static const double defaultLenientThreshold = 0.70;
  static const double defaultStrictThreshold = 0.90;

  final double thresholdValue;
  final BiometricSecurityLevel securityLevel;
  final double manualReviewMargin; // Margin below threshold that prompts manual review rather than hard rejection

  const ThresholdConfig({
    required this.thresholdValue,
    this.securityLevel = BiometricSecurityLevel.balanced,
    this.manualReviewMargin = 0.05,
  }) : assert(thresholdValue >= 0.0 && thresholdValue <= 1.0, 'Threshold must be between 0.0 and 1.0');

  /// Factory for standard balanced security level (Default: 0.80)
  factory ThresholdConfig.balanced() => const ThresholdConfig(
        thresholdValue: defaultBalancedThreshold,
        securityLevel: BiometricSecurityLevel.balanced,
      );

  /// Factory for lenient security level (0.70)
  factory ThresholdConfig.lenient() => const ThresholdConfig(
        thresholdValue: defaultLenientThreshold,
        securityLevel: BiometricSecurityLevel.lenient,
      );

  /// Factory for strict security level (0.90)
  factory ThresholdConfig.strict() => const ThresholdConfig(
        thresholdValue: defaultStrictThreshold,
        securityLevel: BiometricSecurityLevel.strict,
      );

  /// Factory for custom threshold
  factory ThresholdConfig.custom(double value, {double manualReviewMargin = 0.05}) =>
      ThresholdConfig(
        thresholdValue: value.clamp(0.0, 1.0),
        securityLevel: BiometricSecurityLevel.custom,
        manualReviewMargin: manualReviewMargin,
      );

  /// Evaluates whether a similarity score qualifies as verified
  bool isVerified(double score) => score >= thresholdValue;

  /// Evaluates whether a score qualifies for manual teacher review (near threshold)
  bool isEligibleForManualReview(double score) =>
      score < thresholdValue && score >= (thresholdValue - manualReviewMargin);

  Map<String, dynamic> toJson() => {
        'threshold_value': thresholdValue,
        'security_level': securityLevel.name,
        'manual_review_margin': manualReviewMargin,
      };

  factory ThresholdConfig.fromJson(Map<String, dynamic> json) {
    final val = (json['threshold_value'] as num?)?.toDouble() ?? defaultBalancedThreshold;
    final levelName = json['security_level'] as String? ?? 'balanced';
    final margin = (json['manual_review_margin'] as num?)?.toDouble() ?? 0.05;

    final level = BiometricSecurityLevel.values.firstWhere(
      (l) => l.name == levelName,
      orElse: () => BiometricSecurityLevel.balanced,
    );

    return ThresholdConfig(
      thresholdValue: val,
      securityLevel: level,
      manualReviewMargin: margin,
    );
  }

  @override
  String toString() =>
      'ThresholdConfig(val: ${thresholdValue.toStringAsFixed(2)}, level: ${securityLevel.name})';
}
