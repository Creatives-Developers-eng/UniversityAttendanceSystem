import 'dart:math';
import '../interfaces/biometric_types.dart';

/// Evaluates sharpness, illumination, contrast, and dimensions of biometric samples
class QualityChecker {
  /// Minimum overall quality score to consider a sample acceptable (0.0 to 1.0)
  final double minAcceptableScore;

  /// Minimum luminance value (0-255) to avoid underexposed / dark images
  final double minLuminance;

  /// Maximum luminance value (0-255) to avoid overexposed / washed out images
  final double maxLuminance;

  /// Minimum variance to ensure sharp, non-blurry image
  final double minSharpnessVariance;

  const QualityChecker({
    this.minAcceptableScore = 0.60,
    this.minLuminance = 40.0,
    this.maxLuminance = 220.0,
    this.minSharpnessVariance = 15.0,
  });

  /// Evaluates a raw biometric sample and returns a comprehensive QualityCheckResult
  QualityCheckResult evaluateQuality(RawBiometricSample sample) {
    if (!sample.hasValidDimensions) {
      return QualityCheckResult.rejected(
        qualityScore: 0.0,
        sharpnessScore: 0.0,
        illuminationScore: 0.0,
        reason: 'INVALID_SAMPLE_DIMENSIONS',
      );
    }

    final bytes = sample.rawBytes;
    final totalPixels = sample.width * sample.height;

    // 1. Calculate Average Luminance & Variance
    double sumLuma = 0.0;
    final step = max(1, totalPixels ~/ 2000); // Sample up to 2000 pixels for fast evaluation
    int sampledCount = 0;

    for (int i = 0; i < bytes.length && sampledCount < 2000; i += step * 4) {
      if (i + 2 < bytes.length) {
        final luma = 0.299 * bytes[i] + 0.587 * bytes[i + 1] + 0.114 * bytes[i + 2];
        sumLuma += luma;
        sampledCount++;
      }
    }

    if (sampledCount == 0) {
      return QualityCheckResult.rejected(
        qualityScore: 0.0,
        sharpnessScore: 0.0,
        illuminationScore: 0.0,
        reason: 'CORRUPTED_PIXEL_DATA',
      );
    }

    final avgLuma = sumLuma / sampledCount;

    // Calculate Variance (Contrast / Texture metric)
    double sumVariance = 0.0;
    sampledCount = 0;
    for (int i = 0; i < bytes.length && sampledCount < 2000; i += step * 4) {
      if (i + 2 < bytes.length) {
        final luma = 0.299 * bytes[i] + 0.587 * bytes[i + 1] + 0.114 * bytes[i + 2];
        sumVariance += pow(luma - avgLuma, 2);
        sampledCount++;
      }
    }
    final variance = sqrt(sumVariance / sampledCount);

    // 2. Compute Individual Metric Scores (Normalized 0.0 to 1.0)
    // Illumination Score
    double illuminationScore;
    if (avgLuma < minLuminance) {
      illuminationScore = (avgLuma / minLuminance).clamp(0.0, 1.0) * 0.5;
    } else if (avgLuma > maxLuminance) {
      illuminationScore = ((255 - avgLuma) / (255 - maxLuminance)).clamp(0.0, 1.0) * 0.5;
    } else {
      illuminationScore = 1.0;
    }

    // Sharpness Score
    final sharpnessScore = (variance / 60.0).clamp(0.0, 1.0);

    // Overall Quality Score (Weighted Average)
    final qualityScore = (illuminationScore * 0.45) + (sharpnessScore * 0.55);

    if (avgLuma < minLuminance) {
      return QualityCheckResult.rejected(
        qualityScore: qualityScore,
        sharpnessScore: sharpnessScore,
        illuminationScore: illuminationScore,
        reason: 'UNDEREXPOSED_IMAGE',
      );
    }

    if (avgLuma > maxLuminance) {
      return QualityCheckResult.rejected(
        qualityScore: qualityScore,
        sharpnessScore: sharpnessScore,
        illuminationScore: illuminationScore,
        reason: 'OVEREXPOSED_IMAGE',
      );
    }

    if (variance < minSharpnessVariance) {
      return QualityCheckResult.rejected(
        qualityScore: qualityScore,
        sharpnessScore: sharpnessScore,
        illuminationScore: illuminationScore,
        reason: 'BLURRY_IMAGE',
      );
    }

    if (qualityScore < minAcceptableScore) {
      return QualityCheckResult.rejected(
        qualityScore: qualityScore,
        sharpnessScore: sharpnessScore,
        illuminationScore: illuminationScore,
        reason: 'LOW_QUALITY_SAMPLE',
      );
    }

    return QualityCheckResult.acceptable(
      qualityScore: qualityScore,
      sharpnessScore: sharpnessScore,
      illuminationScore: illuminationScore,
    );
  }
}
