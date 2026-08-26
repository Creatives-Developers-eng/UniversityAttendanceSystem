import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Immutable normalized feature vector representing extracted biometric facial / iris landmarks
class FeatureVector {
  final Float32List values;
  final int dimension;

  FeatureVector(List<double> rawValues)
      : values = Float32List.fromList(rawValues),
        dimension = rawValues.length;

  FeatureVector.fromFloat32List(this.values) : dimension = values.length;

  /// Creates a zero-mean, L2-normalized (L2-norm = 1.0) feature vector for biometric comparison
  factory FeatureVector.normalized(List<double> rawValues) {
    if (rawValues.isEmpty) return FeatureVector(rawValues);

    double sum = 0.0;
    for (final v in rawValues) {
      sum += v;
    }
    final mean = sum / rawValues.length;

    double sumSquares = 0.0;
    final centered = List<double>.filled(rawValues.length, 0.0);
    for (int i = 0; i < rawValues.length; i++) {
      final diff = rawValues[i] - mean;
      centered[i] = diff;
      sumSquares += diff * diff;
    }

    final norm = sqrt(sumSquares);
    if (norm == 0.0) {
      return FeatureVector(rawValues);
    }

    final normalized = centered.map((v) => v / norm).toList();
    return FeatureVector(normalized);
  }

  /// Calculates the Euclidean L2 norm of the vector
  double computeL2Norm() {
    double sum = 0.0;
    for (int i = 0; i < values.length; i++) {
      sum += values[i] * values[i];
    }
    return sqrt(sum);
  }

  /// Calculates dot product with another feature vector
  double dotProduct(FeatureVector other) {
    if (dimension != other.dimension) {
      throw ArgumentError('Feature vector dimensions must match ($dimension != ${other.dimension})');
    }
    double dot = 0.0;
    for (int i = 0; i < dimension; i++) {
      dot += values[i] * other.values[i];
    }
    return dot;
  }

  /// Serializes the float32 vector into a byte array
  Uint8List toBytes() {
    final byteData = ByteData(dimension * 4);
    for (int i = 0; i < dimension; i++) {
      byteData.setFloat32(i * 4, values[i], Endian.little);
    }
    return byteData.buffer.asUint8List();
  }

  /// Deserializes a byte array back into a FeatureVector
  factory FeatureVector.fromBytes(Uint8List bytes) {
    final totalFloats = bytes.length ~/ 4;
    final byteData = ByteData.sublistView(bytes);
    final list = Float32List(totalFloats);
    for (int i = 0; i < totalFloats; i++) {
      list[i] = byteData.getFloat32(i * 4, Endian.little);
    }
    return FeatureVector.fromFloat32List(list);
  }

  /// Converts to base64 string
  String toBase64() => base64Encode(toBytes());

  /// Restores from base64 string
  factory FeatureVector.fromBase64(String encoded) =>
      FeatureVector.fromBytes(base64Decode(encoded));

  List<double> toList() => List<double>.unmodifiable(values);

  @override
  String toString() => 'FeatureVector(dim: $dimension, norm: ${computeL2Norm().toStringAsFixed(4)})';
}
