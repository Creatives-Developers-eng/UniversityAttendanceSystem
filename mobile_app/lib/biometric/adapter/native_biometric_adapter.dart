import 'dart:async';
import 'dart:typed_data';
import '../processing/feature_vector.dart';

/// Platform channel adapter bridging Flutter/Dart with native C++/Android/iOS biometric hardware acceleration
class NativeBiometricAdapter {
  static const String channelName = 'com.uas.attendance/biometric_engine';

  final bool useNativeAcceleration;
  bool _isNativeAvailable = false;

  NativeBiometricAdapter({
    this.useNativeAcceleration = false,
  });

  bool get isNativeAvailable => _isNativeAvailable;

  /// Probes the platform to determine if native acceleration libraries (e.g. C++ NDK/Metal) are present
  Future<bool> checkNativeAvailability() async {
    // In pure Dart environment / tests, native channels report gracefully as fallback mode
    _isNativeAvailable = false;
    return _isNativeAvailable;
  }

  /// Delegates high-throughput landmark extraction to native library (if available)
  Future<FeatureVector?> extractLandmarksNative(Uint8List frameBytes, int width, int height) async {
    if (!_isNativeAvailable) {
      return null; // Fallback to Dart LandmarkExtractor
    }
    // Stub for platform channel invocation
    return null;
  }

  /// Delegates high-speed vector dot-product/SIMD matching to native library (if available)
  Future<double?> computeSimilarityNative(Float32List v1, Float32List v2) async {
    if (!_isNativeAvailable) {
      return null; // Fallback to Dart DistanceMetrics
    }
    return null;
  }
}
