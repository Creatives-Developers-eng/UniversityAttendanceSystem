import 'dart:typed_data';
import '../interfaces/biometric_types.dart';

/// Supported pixel formats for captured camera frames
enum PixelFormat {
  yuv420,
  bgra8888,
  rgba8888,
  grayscale8,
}

/// Buffer representing a single video frame captured from the device camera
class FrameBuffer {
  final Uint8List bytes;
  final int width;
  final int height;
  final PixelFormat format;
  final int timestamp;
  final int rotationDegrees;

  const FrameBuffer({
    required this.bytes,
    required this.width,
    required this.height,
    this.format = PixelFormat.rgba8888,
    required this.timestamp,
    this.rotationDegrees = 0,
  });

  /// Total number of bytes in this frame
  int get byteLength => bytes.length;

  /// Aspect ratio (width / height)
  double get aspectRatio => height == 0 ? 1.0 : width / height;

  /// Whether the frame is within recommended resolution range for facial biometric analysis (e.g. 480x640 to 1080x1920)
  bool get isResolutionAcceptable =>
      width >= 240 && height >= 320 && width <= 3840 && height <= 2160;

  /// Converts this FrameBuffer into a standard RawBiometricSample
  RawBiometricSample toRawSample({
    BiometricSensorType sensorType = BiometricSensorType.camera,
  }) {
    return RawBiometricSample(
      rawBytes: bytes,
      width: width,
      height: height,
      sensorType: sensorType,
      timestamp: timestamp,
      metadata: {
        'format': format.name,
        'rotation': rotationDegrees,
        'aspect_ratio': aspectRatio,
      },
    );
  }

  /// Extracts a simulated or normalized 8-bit grayscale intensity plane
  Uint8List toGrayscaleLuminance() {
    if (format == PixelFormat.grayscale8) {
      return bytes;
    }

    final totalPixels = width * height;
    final luminance = Uint8List(totalPixels);

    if (bytes.length >= totalPixels * 4) {
      // RGBA or BGRA format: Y = 0.299R + 0.587G + 0.114B
      for (int i = 0; i < totalPixels; i++) {
        final offset = i * 4;
        final r = bytes[offset];
        final g = bytes[offset + 1];
        final b = bytes[offset + 2];
        luminance[i] = ((0.299 * r) + (0.587 * g) + (0.114 * b)).round().clamp(0, 255);
      }
    } else {
      // Fallback: direct copy / truncation
      final copyLength = bytes.length < totalPixels ? bytes.length : totalPixels;
      for (int i = 0; i < copyLength; i++) {
        luminance[i] = bytes[i];
      }
    }

    return luminance;
  }
}
