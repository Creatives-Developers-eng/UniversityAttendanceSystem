import 'dart:math';
import 'dart:typed_data';
import '../processing/feature_vector.dart';

/// Pure Dart mathematical distance and similarity metrics for biometric feature comparison
class DistanceMetrics {
  const DistanceMetrics._();

  /// Computes Cosine Similarity between two zero-mean normalized feature vectors: (A . B) / (||A|| * ||B||)
  /// Returns a normalized similarity score between 0.0 (orthogonal/opposite) and 1.0 (identical)
  static double cosineSimilarity(FeatureVector v1, FeatureVector v2) {
    if (v1.dimension != v2.dimension) {
      throw ArgumentError('Feature vector dimensions must match (${v1.dimension} != ${v2.dimension})');
    }

    double dot = 0.0;
    double norm1 = 0.0;
    double norm2 = 0.0;

    for (int i = 0; i < v1.dimension; i++) {
      final a = v1.values[i];
      final b = v2.values[i];
      dot += a * b;
      norm1 += a * a;
      norm2 += b * b;
    }

    final denominator = sqrt(norm1) * sqrt(norm2);
    if (denominator == 0.0) return 0.0;

    final cosSim = dot / denominator;
    // Map cosine from [-1.0, 1.0] to [0.0, 1.0]
    return ((cosSim + 1.0) / 2.0).clamp(0.0, 1.0);
  }

  /// Computes Euclidean L2 Distance: sqrt(sum((a_i - b_i)^2))
  static double euclideanDistance(FeatureVector v1, FeatureVector v2) {
    if (v1.dimension != v2.dimension) {
      throw ArgumentError('Feature vector dimensions must match (${v1.dimension} != ${v2.dimension})');
    }

    double sum = 0.0;
    for (int i = 0; i < v1.dimension; i++) {
      final diff = v1.values[i] - v2.values[i];
      sum += diff * diff;
    }

    return sqrt(sum);
  }

  /// Converts Euclidean Distance to a bounded similarity score: 1.0 / (1.0 + distance)
  static double euclideanSimilarity(FeatureVector v1, FeatureVector v2) {
    final dist = euclideanDistance(v1, v2);
    return (1.0 / (1.0 + dist)).clamp(0.0, 1.0);
  }

  /// Computes Hamming distance (number of bit differences) between two byte arrays
  static int hammingDistance(Uint8List b1, Uint8List b2) {
    final len = min(b1.length, b2.length);
    int dist = 0;

    for (int i = 0; i < len; i++) {
      int xor = b1[i] ^ b2[i];
      while (xor > 0) {
        dist += xor & 1;
        xor >>= 1;
      }
    }

    dist += (b1.length - len) * 8;
    dist += (b2.length - len) * 8;

    return dist;
  }

  /// Converts Hamming distance into a normalized similarity score (0.0 to 1.0)
  static double hammingSimilarity(Uint8List b1, Uint8List b2) {
    final totalBits = max(b1.length, b2.length) * 8;
    if (totalBits == 0) return 1.0;

    final dist = hammingDistance(b1, b2);
    return ((totalBits - dist) / totalBits).clamp(0.0, 1.0);
  }
}
