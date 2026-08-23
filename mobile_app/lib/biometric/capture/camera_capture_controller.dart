import 'dart:async';
import '../interfaces/biometric_types.dart';
import 'frame_buffer.dart';

/// إعدادات تهيئة ومواصفات التقاط الإطارات الحيوية من الكاميرا
class CameraCaptureConfig {
  final int targetWidth;
  final int targetHeight;
  final BiometricSensorType preferredSensor;
  final Duration captureTimeout;
  final int targetFps;
  final bool enableLivenessCapture;

  const CameraCaptureConfig({
    this.targetWidth = 640,
    this.targetHeight = 480,
    this.preferredSensor = BiometricSensorType.face,
    this.captureTimeout = const Duration(seconds: 10),
    this.targetFps = 15,
    this.enableLivenessCapture = true,
  });

  /// الدقة الكلية المقدرة بالبكسل
  int get totalPixels => targetWidth * targetHeight;

  /// التحقق من منطقية الأبعاد للأجهزة المحمولة
  bool get isValidResolution => targetWidth > 0 && targetHeight > 0;
}

/// الحالات التشغيلية لوحدة التحكم بالالتقاط
enum CameraCaptureState {
  uninitialized,
  initializing,
  streaming,
  paused,
  disposed,
  error,
}

/// وحدة التحكم في التقاط الإطارات الحيوية وإدارة تدفق الكاميرا (CameraCaptureController)
///
/// مسؤولة عن إدارة حالة الكاميرا، استلام إطارات الصور، توجيهها للمخزن المؤقت،
/// وإتاحة بث مستمر [Stream] لمعالجات الحيوية والتعرف على الوجه والعين.
class CameraCaptureController {
  final CameraCaptureConfig config;
  final FrameBufferManager bufferManager;
  final StreamController<BiometricFrame> _frameStreamController =
      StreamController<BiometricFrame>.broadcast();

  CameraCaptureState _state = CameraCaptureState.uninitialized;
  String? _lastErrorMessage;

  CameraCaptureController({
    CameraCaptureConfig? config,
    FrameBufferManager? bufferManager,
  })  : config = config ?? const CameraCaptureConfig(),
        bufferManager = bufferManager ?? FrameBufferManager();

  /// الحالة التشغيلية الحالية لوحدة التحكم
  CameraCaptureState get state => _state;

  /// هل الكاميرا في حالة بث الإطارات النشط
  bool get isStreaming => _state == CameraCaptureState.streaming;

  /// رسالة الخطأ الأخيرة إن وجدت
  String? get lastErrorMessage => _lastErrorMessage;

  /// مجرى بث الإطارات الحيوية الملتقطة
  Stream<BiometricFrame> get frameStream => _frameStreamController.stream;

  /// أحدث إطار تم التقاطه وحفظه بالمخزن المؤقت
  BiometricFrame? get latestFrame => bufferManager.getLatest();

  /// تهيئة وحدة التحكم بالكاميرا والتحقق من التجهيزات
  Future<void> initialize() async {
    if (_state == CameraCaptureState.disposed) {
      throw const BiometricSensorException('لا يمكن تهيئة وحدة تحكم تم التخلص منها (Disposed)');
    }
    _state = CameraCaptureState.initializing;
    try {
      if (!config.isValidResolution) {
        throw const BiometricSensorException(
          'أبعاد الكاميرا المطلوبة غير صالحة',
          code: 'INVALID_RESOLUTION',
        );
      }
      _state = CameraCaptureState.paused;
    } catch (e) {
      _state = CameraCaptureState.error;
      _lastErrorMessage = e.toString();
      rethrow;
    }
  }

  /// بدء بث الإطارات الحيوية من الكاميرا
  Future<void> startStreaming() async {
    if (_state == CameraCaptureState.uninitialized) {
      await initialize();
    }
    if (_state == CameraCaptureState.disposed) {
      throw const BiometricSensorException('وحدة التحكم غير متاحة للبث');
    }
    _state = CameraCaptureState.streaming;
  }

  /// حقن واستقبال إطار حيوي جديد وإدراجه بالمخزن المؤقت وبثه للمشتركين
  void emitFrame(BiometricFrame frame) {
    if (_state != CameraCaptureState.streaming) {
      return;
    }
    bufferManager.push(frame);
    if (!_frameStreamController.isClosed) {
      _frameStreamController.add(frame);
    }
  }

  /// إيقاف البث مؤقتاً
  void pauseStreaming() {
    if (_state == CameraCaptureState.streaming) {
      _state = CameraCaptureState.paused;
    }
  }

  /// استئناف بث الإطارات
  void resumeStreaming() {
    if (_state == CameraCaptureState.paused) {
      _state = CameraCaptureState.streaming;
    }
  }

  /// التقاط إطار فردي موثق وتحويله مباشرة إلى [RawBiometricSample] ضمن المهلة الزمنية
  Future<RawBiometricSample> captureSingleFrame({Duration? timeout}) async {
    final effectiveTimeout = timeout ?? config.captureTimeout;

    if (_state == CameraCaptureState.uninitialized) {
      await initialize();
    }
    if (!isStreaming) {
      await startStreaming();
    }

    final latest = bufferManager.getLatest();
    if (latest != null && latest.isNotEmpty) {
      return latest.toRawSample(sensorType: config.preferredSensor);
    }

    try {
      final frame = await frameStream.first.timeout(effectiveTimeout);
      return frame.toRawSample(sensorType: config.preferredSensor);
    } on TimeoutException {
      throw const BiometricSensorException(
        'انتهت المهلة الزمنية لالتقاط الإطار الحيوي من الكاميرا',
        code: 'SENSOR_TIMEOUT',
      );
    }
  }

  /// إيقاف البث وتفريغ المخزن المؤقت للذاكرة
  Future<void> stopStreaming() async {
    _state = CameraCaptureState.paused;
    bufferManager.clearAndZero();
  }

  /// التخلص النهائي من الموارد وإغلاق مجاري البث وتصفير الذاكرة
  Future<void> dispose() async {
    _state = CameraCaptureState.disposed;
    bufferManager.clearAndZero();
    await _frameStreamController.close();
  }
}
