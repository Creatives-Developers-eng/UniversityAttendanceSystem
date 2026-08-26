import '../interfaces/biometric_types.dart';
import '../processing/feature_vector.dart';
import '../templates/biometric_template.dart';
import '../templates/template_generator.dart';
import 'distance_metrics.dart';

/// Matching algorithm executing 1:1 biometric comparison between source and reference templates
class BiometricMatcher {
  final TemplateGenerator _templateGenerator;
  final String primaryMetric;

  const BiometricMatcher({
    TemplateGenerator? templateGenerator,
    this.primaryMetric = 'Cosine',
  }) : _templateGenerator = templateGenerator ?? const TemplateGenerator();

  /// Compares two encrypted BiometricTemplates
  BiometricComparisonResult compareTemplates({
    required BiometricTemplate sourceTemplate,
    required BiometricTemplate referenceTemplate,
  }) {
    // 1. Fast Hash Check (Exact duplicate / identical template shortcut)
    if (sourceTemplate.templateHash == referenceTemplate.templateHash) {
      return const BiometricComparisonResult(
        similarityScore: 1.0,
        distance: 0.0,
        metricName: 'HashMatch',
      );
    }

    // 2. Decrypt vectors for mathematical comparison
    final sourceVector = _templateGenerator.decryptTemplate(sourceTemplate);
    final referenceVector = _templateGenerator.decryptTemplate(referenceTemplate);

    return compareVectors(
      sourceVector: sourceVector,
      referenceVector: referenceVector,
    );
  }

  /// Compares a live source FeatureVector directly against an enrolled BiometricTemplate
  BiometricComparisonResult compareVectorToTemplate({
    required FeatureVector sourceVector,
    required BiometricTemplate referenceTemplate,
  }) {
    final referenceVector = _templateGenerator.decryptTemplate(referenceTemplate);

    return compareVectors(
      sourceVector: sourceVector,
      referenceVector: referenceVector,
    );
  }

  /// Compares two FeatureVectors directly
  BiometricComparisonResult compareVectors({
    required FeatureVector sourceVector,
    required FeatureVector referenceVector,
  }) {
    if (primaryMetric == 'Euclidean') {
      final dist = DistanceMetrics.euclideanDistance(sourceVector, referenceVector);
      final score = DistanceMetrics.euclideanSimilarity(sourceVector, referenceVector);
      return BiometricComparisonResult(
        similarityScore: score,
        distance: dist,
        metricName: 'Euclidean',
      );
    }

    // Default: Cosine Similarity
    final cosSim = DistanceMetrics.cosineSimilarity(sourceVector, referenceVector);
    final dist = 1.0 - cosSim;

    return BiometricComparisonResult(
      similarityScore: cosSim,
      distance: dist,
      metricName: 'Cosine',
    );
  }
}
