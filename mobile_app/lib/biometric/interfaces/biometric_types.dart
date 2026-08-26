import 'dart:typed_data';

/// Types of biometric sensors supported by the engine
enum BiometricSensorType {
  /// Front/rear mobile camera for face and iris biometric capture
  camera,

  /// Hardware fingerprint scanner (if available on device)
  fingerprint,

  /// Combined multimodal capture
  multimodal,
}

/// Raw captured biometric sample from device sensor
class RawBiometricSample {
  /// Raw binary data of the sample (pixels/sensor buffer)
  final Uint8List rawBytes;

  /// Width in pixels (for image/camera frames)
  final int width;

  /// Height in pixels (for image/camera frames)
  final int height;

  /// Sensor type that produced this sample
  final BiometricSensorType sensorType;

  /// Timestamp when the sample was captured
  final int timestamp;

  /// Metadata or camera settings (e.g. focal length, exposure)
  final Map<String, dynamic> metadata;

  const RawBiometricSample({
    required this.rawBytes,
    required this.width,
    required this.height,
    required this.sensorType,
    required this.timestamp,
    this.metadata = const {},
  });

  /// Total number of bytes in raw sample
  int get byteLength => rawBytes.length;

  /// Whether the sample has valid non-zero dimensions
  bool get hasValidDimensions => width > 0 && height > 0 && rawBytes.isNotEmpty;
}

/// Result of evaluating sample quality
class QualityCheckResult {
  /// Overall quality score between 0.0 (unusable) and 1.0 (pristine)
  final double qualityScore;

  /// Sharpness / contrast metric (0.0 to 1.0)
  final double sharpnessScore;

  /// Illumination / brightness adequacy (0.0 to 1.0)
  final double illuminationScore;

  /// Whether the sample passes the minimum quality threshold
  final bool isAcceptable;

  /// Error or warning code if quality is substandard
  final String? rejectionReason;

  const QualityCheckResult({
    required this.qualityScore,
    required this.sharpnessScore,
    required this.illuminationScore,
    required this.isAcceptable,
    this.rejectionReason,
  });

  factory QualityCheckResult.acceptable({
    required double qualityScore,
    required double sharpnessScore,
    required double illuminationScore,
  }) {
    return QualityCheckResult(
      qualityScore: qualityScore,
      sharpnessScore: sharpnessScore,
      illuminationScore: illuminationScore,
      isAcceptable: true,
    );
  }

  factory QualityCheckResult.rejected({
    required double qualityScore,
    required double sharpnessScore,
    required double illuminationScore,
    required String reason,
  }) {
    return QualityCheckResult(
      qualityScore: qualityScore,
      sharpnessScore: sharpnessScore,
      illuminationScore: illuminationScore,
      isAcceptable: false,
      rejectionReason: reason,
    );
  }
}

/// Result of evaluating sample liveness (anti-spoofing)
class LivenessCheckResult {
  /// Liveness probability score (0.0 to 1.0)
  final double livenessScore;

  /// Whether the sample is confirmed to be from a live person
  final bool isLive;

  /// Confidence rating
  final double confidence;

  /// Specific anti-spoofing checks passed (e.g., eye blink, micro-movement)
  final List<String> passedChecks;

  const LivenessCheckResult({
    required this.livenessScore,
    required this.isLive,
    required this.confidence,
    this.passedChecks = const [],
  });

  factory LivenessCheckResult.live({
    required double livenessScore,
    required double confidence,
    List<String> passedChecks = const [],
  }) {
    return LivenessCheckResult(
      livenessScore: livenessScore,
      isLive: true,
      confidence: confidence,
      passedChecks: passedChecks,
    );
  }

  factory LivenessCheckResult.spoofDetected({
    required double livenessScore,
    required double confidence,
  }) {
    return LivenessCheckResult(
      livenessScore: livenessScore,
      isLive: false,
      confidence: confidence,
      passedChecks: const [],
    );
  }
}

/// Result of comparing two biometric templates
class BiometricComparisonResult {
  /// Similarity score between 0.0 (completely dissimilar) and 1.0 (exact match)
  final double similarityScore;

  /// Mathematical distance metric used for calculation
  final double distance;

  /// Metric algorithm name (e.g. "Cosine", "Euclidean", "Hamming")
  final String metricName;

  const BiometricComparisonResult({
    required this.similarityScore,
    required this.distance,
    required this.metricName,
  });
}
