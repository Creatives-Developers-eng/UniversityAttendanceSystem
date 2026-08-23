import 'dart:typed_data';
import '../interfaces/biometric_types.dart';

/// كائن يمثل الإطار الحيوي الملتقط من الكاميرا مع الأبعاد والخصائص الفنية.
class BiometricFrame {
  final Uint8List bytes;
  final int width;
  final int height;
  final int rotationDegrees;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const BiometricFrame({
    required this.bytes,
    required this.width,
    required this.height,
    this.rotationDegrees = 0,
    required this.timestamp,
    this.metadata = const {},
  });

  /// نسبة العرض إلى الارتفاع للإطار
  double get aspectRatio => height == 0 ? 0.0 : width / height;

  /// حجم مصفوفة البايتات
  int get byteLength => bytes.length;

  /// هل الإطار فارغ من البيانات
  bool get isEmpty => bytes.isEmpty;

  /// هل الإطار يحتوي على بيانات صالحة
  bool get isNotEmpty => bytes.isNotEmpty;

  /// تحويل الإطار إلى كائن العينة الحيوية الخام [RawBiometricSample]
  RawBiometricSample toRawSample({
    BiometricSensorType sensorType = BiometricSensorType.face,
  }) {
    return RawBiometricSample(
      sampleData: bytes,
      sensorType: sensorType,
      timestamp: timestamp,
      metadata: {
        'width': width,
        'height': height,
        'rotation': rotationDegrees,
        ...metadata,
      },
    );
  }

  /// تصفير مصفوفة البايتات الحيوية في الذاكرة لضمان الخصوصية ومنع استرجاع الصورة
  void zeroOut() {
    for (int i = 0; i < bytes.length; i++) {
      bytes[i] = 0;
    }
  }

  @override
  String toString() =>
      'BiometricFrame(${width}x$height, rotation: ${rotationDegrees}°, bytes: $byteLength, timestamp: $timestamp)';
}

/// مدير المخزن المؤقت للإطارات الحيوية (Memory-Safe Frame Buffer)
///
/// يدير تدفق الإطارات الملتقطة في الذاكرة الحية، ويوفر آلية تصفير وتفريغ فورية
/// لحماية الخصوصية ومنع تسريب الذاكرة (Memory Leaks).
class FrameBufferManager {
  final int maxCapacity;
  final List<BiometricFrame> _buffer = [];

  FrameBufferManager({this.maxCapacity = 5}) {
    if (maxCapacity <= 0) {
      throw ArgumentError('يجب أن تكون سعة المخزن المؤقت أكبر من صفر');
    }
  }

  /// عدد الإطارات المحفوظة حالياً بالمخزن
  int get count => _buffer.length;

  /// هل المخزن ممتلئ
  bool get isFull => _buffer.length >= maxCapacity;

  /// هل المخزن فارغ
  bool get isEmpty => _buffer.isEmpty;

  /// إضافة إطار جديد للمخزن، مع حذف وتصفير أقدم إطار في حال الامتلاء (FIFO)
  void push(BiometricFrame frame) {
    if (isFull) {
      final oldest = _buffer.removeAt(0);
      oldest.zeroOut();
    }
    _buffer.add(frame);
  }

  /// جلب أحدث إطار ملتقط من المخزن
  BiometricFrame? getLatest() {
    if (_buffer.isEmpty) return null;
    return _buffer.last;
  }

  /// تفريغ المخزن وتصفير كافة بايتات الإطارات الحيوية من الذاكرة تماماً
  void clearAndZero() {
    for (final frame in _buffer) {
      frame.zeroOut();
    }
    _buffer.clear();
  }
}
