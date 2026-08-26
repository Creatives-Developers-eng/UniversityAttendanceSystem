import 'dart:async';
import 'dart:typed_data';
import 'frame_buffer.dart';

/// Camera lens orientation
enum CameraLens {
  front,
  back,
}

/// Controller managing camera lifecycle, hardware resolution, and frame capture
class CameraCaptureController {
  final CameraLens lens;
  final int targetWidth;
  final int targetHeight;
  final int fps;

  bool _isInitialized = false;
  bool _isStreaming = false;
  FrameBuffer? _lastCapturedFrame;

  final StreamController<FrameBuffer> _frameStreamController =
      StreamController<FrameBuffer>.broadcast();

  CameraCaptureController({
    this.lens = CameraLens.front,
    this.targetWidth = 640,
    this.targetHeight = 480,
    this.fps = 30,
  });

  bool get isInitialized => _isInitialized;
  bool get isStreaming => _isStreaming;
  FrameBuffer? get lastCapturedFrame => _lastCapturedFrame;
  Stream<FrameBuffer> get frameStream => _frameStreamController.stream;

  /// Initializes the camera hardware interface
  Future<bool> initialize() async {
    // Hardware initialization simulation / pure Dart bridge
    _isInitialized = true;
    return true;
  }

  /// Starts streaming camera frames to listeners
  Future<void> startStream() async {
    if (!_isInitialized) {
      await initialize();
    }
    _isStreaming = true;
  }

  /// Stops the active frame stream
  Future<void> stopStream() async {
    _isStreaming = false;
  }

  /// Captures a single still frame directly from the camera
  Future<FrameBuffer> captureSingleFrame({
    int timeoutMs = 3000,
    Uint8List? injectedFrameBytes,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final totalBytes = targetWidth * targetHeight * 4;

    // Use injected test bytes or synthesize standard frame data
    final bytes = injectedFrameBytes ?? Uint8List(totalBytes);
    if (injectedFrameBytes == null) {
      // Fill sample pattern for testing / simulation
      for (int i = 0; i < totalBytes; i++) {
        bytes[i] = ((i * 17) % 256);
      }
    }

    final frame = FrameBuffer(
      bytes: bytes,
      width: targetWidth,
      height: targetHeight,
      format: PixelFormat.rgba8888,
      timestamp: timestamp,
      rotationDegrees: lens == CameraLens.front ? 270 : 90,
    );

    _lastCapturedFrame = frame;
    if (!_frameStreamController.isClosed) {
      _frameStreamController.add(frame);
    }

    return frame;
  }

  /// Releases all camera resources
  Future<void> dispose() async {
    _isStreaming = false;
    _isInitialized = false;
    await _frameStreamController.close();
  }
}
