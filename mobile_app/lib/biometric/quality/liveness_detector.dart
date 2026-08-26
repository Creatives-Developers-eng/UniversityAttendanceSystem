import 'dart:math';
import '../interfaces/biometric_types.dart';

/// Detector for biometric liveness and presentation attack detection (anti-spoofing)
class LivenessDetector {
  /// Minimum liveness score to consider a sample from a live human (0.0 to 1.0)
  final double minLivenessThreshold;

  const LivenessDetector({
    this.minLivenessThreshold = 0.50,
  });

  /// Evaluates single or sequential biometric samples for liveness indicators
  LivenessCheckResult evaluateLiveness({
    required RawBiometricSample currentSample,
    RawBiometricSample? previousSample,
  }) {
    if (!currentSample.hasValidDimensions) {
      return LivenessCheckResult.spoofDetected(
        livenessScore: 0.0,
        confidence: 1.0,
      );
    }

    final List<String> passedChecks = [];
    double scoreAcc = 0.0;

    // Check 1: Texture & Frequency Spectrum Analysis (Detect paper / flat screen reflections)
    final textureScore = _analyzeTextureHighFrequency(currentSample.rawBytes);
    if (textureScore >= 0.15) {
      passedChecks.add('NATURAL_SKIN_TEXTURE');
      scoreAcc += 0.40;
    }

    // Check 2: Color Gradient & Specular Reflection (Detect flat 2D printouts)
    final colorDepthScore = _analyzeColorDepthAndGradients(currentSample.rawBytes);
    if (colorDepthScore >= 0.15) {
      passedChecks.add('3D_DEPTH_GRADIENT');
      scoreAcc += 0.35;
    }

    // Check 3: Micro-movement / Frame Delta (if sequential frame provided)
    if (previousSample != null &&
        previousSample.width == currentSample.width &&
        previousSample.height == currentSample.height) {
      final delta = _computeFrameDelta(previousSample.rawBytes, currentSample.rawBytes);
      // Natural micro-movement should be > 0.002 and < 0.40 (too high = complete scene change)
      if (delta > 0.002 && delta < 0.40) {
        passedChecks.add('NATURAL_MICRO_MOVEMENT');
        scoreAcc += 0.25;
      }
    } else {
      // Single frame default baseline allowance
      scoreAcc += 0.25;
    }

    final finalScore = scoreAcc.clamp(0.0, 1.0);
    final isLive = finalScore >= minLivenessThreshold;

    if (isLive) {
      return LivenessCheckResult.live(
        livenessScore: finalScore,
        confidence: 0.85,
        passedChecks: passedChecks,
      );
    } else {
      return LivenessCheckResult.spoofDetected(
        livenessScore: finalScore,
        confidence: 0.80,
      );
    }
  }

  double _analyzeTextureHighFrequency(List<int> bytes) {
    if (bytes.length < 100) return 0.5;
    int transitions = 0;
    final maxSamples = min(bytes.length - 1, 1000);

    for (int i = 0; i < maxSamples; i += 4) {
      final diff = (bytes[i] - bytes[i + 1]).abs();
      if (diff > 8) transitions++;
    }

    return (transitions / (maxSamples / 4)).clamp(0.0, 1.0);
  }

  double _analyzeColorDepthAndGradients(List<int> bytes) {
    if (bytes.length < 12) return 0.5;
    double variance = 0.0;
    final maxSamples = min(bytes.length - 4, 1000);

    for (int i = 0; i < maxSamples; i += 8) {
      final r = bytes[i];
      final g = bytes[i + 1];
      final b = bytes[i + 2];
      final maxVal = max(r, max(g, b));
      final minVal = min(r, min(g, b));
      variance += (maxVal - minVal);
    }

    final avgDiff = variance / (maxSamples / 8);
    return (avgDiff / 80.0).clamp(0.0, 1.0);
  }

  double _computeFrameDelta(List<int> b1, List<int> b2) {
    final len = min(b1.length, b2.length);
    if (len == 0) return 0.0;

    int totalDiff = 0;
    int sampled = 0;
    for (int i = 0; i < len; i += 16) {
      totalDiff += (b1[i] - b2[i]).abs();
      sampled++;
    }

    if (sampled == 0) return 0.0;
    return (totalDiff / (sampled * 255.0));
  }
}
