import 'dart:typed_data';

/// الأنواع الرسمية لمستشعرات القياسات الحيوية المعتمدة في النظام.
enum BiometricSensorType {
  fingerprint,
  iris,
  face,
  other,
}

/// الحالات الرسمية لنتائج التحقق الحيوي المعتمدة في بروتوكول البصمة ودستور المشروع.
enum BiometricVerificationStatus {
  verified,
  unverified,
  sensorUnavailable,
  sensorTimeout,
  captureCancelled,
  lowQuality,
  featureExtractionFailed,
  encryptionError,
  corruptedTemplate,
  thresholdNotConfigured,
}

/// كائن قيمة غير قابل للتعديل يمثل العينة الحيوية الخام الملتقطة من المستشعر.
class RawBiometricSample {
  final Uint8List sampleData;
  final BiometricSensorType sensorType;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const RawBiometricSample({
    required this.sampleData,
    required this.sensorType,
    required this.timestamp,
    this.metadata = const {},
  });

  bool get hasData => sampleData.isNotEmpty;
  int get byteLength => sampleData.length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawBiometricSample &&
          runtimeType == other.runtimeType &&
          sensorType == other.sensorType &&
          timestamp == other.timestamp &&
          sampleData.length == other.sampleData.length;

  @override
  int get hashCode => sensorType.hashCode ^ timestamp.hashCode ^ sampleData.length.hashCode;

  @override
  String toString() =>
      'RawBiometricSample(sensorType: $sensorType, bytes: $byteLength, timestamp: $timestamp)';
}

/// كائن قيمة يمثل نتيجة فحص جودة ووضوح العينة الحيوية.
class BiometricQualityResult {
  final bool isAcceptable;
  final double qualityScore;
  final String? message;
  final Map<String, dynamic> diagnosticInfo;

  const BiometricQualityResult({
    required this.isAcceptable,
    required this.qualityScore,
    this.message,
    this.diagnosticInfo = const {},
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiometricQualityResult &&
          runtimeType == other.runtimeType &&
          isAcceptable == other.isAcceptable &&
          qualityScore == other.qualityScore &&
          message == other.message;

  @override
  int get hashCode => isAcceptable.hashCode ^ qualityScore.hashCode ^ message.hashCode;

  @override
  String toString() =>
      'BiometricQualityResult(isAcceptable: $isAcceptable, score: $qualityScore, message: $message)';
}

/// نموذج القالب الحيوي المشفر المطابق لجدول biometric_templates في قاموس قاعدة البيانات.
class BiometricTemplate {
  final String id;
  final String studentId;
  final String templateHash;
  final String encryptedTemplateData;
  final DateTime createdAt;
  final String version;

  const BiometricTemplate({
    required this.id,
    required this.studentId,
    required this.templateHash,
    required this.encryptedTemplateData,
    required this.createdAt,
    this.version = '1.0.0',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'template_hash': templateHash,
      'encrypted_template_data': encryptedTemplateData,
      'created_at': createdAt.toIso8601String(),
      'version': version,
    };
  }

  factory BiometricTemplate.fromMap(Map<String, dynamic> map) {
    return BiometricTemplate(
      id: map['id'] as String,
      studentId: map['student_id'] as String,
      templateHash: map['template_hash'] as String,
      encryptedTemplateData: map['encrypted_template_data'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      version: map['version'] as String? ?? '1.0.0',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiometricTemplate &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          studentId == other.studentId &&
          templateHash == other.templateHash &&
          version == other.version;

  @override
  int get hashCode =>
      id.hashCode ^ studentId.hashCode ^ templateHash.hashCode ^ version.hashCode;

  @override
  String toString() =>
      'BiometricTemplate(id: $id, studentId: $studentId, hash: $templateHash, version: $version)';
}

/// كائن قيمة يمثل نتيجة اتخاذ قرار التحقق النهائي المعتمد في المنظومة.
class BiometricVerificationResult {
  final BiometricVerificationStatus status;
  final bool isVerified;
  final double similarityScore;
  final double configurableThreshold;
  final bool reviewRequired;
  final String? studentId;
  final String message;
  final DateTime timestamp;

  const BiometricVerificationResult({
    required this.status,
    required this.isVerified,
    required this.similarityScore,
    required this.configurableThreshold,
    required this.reviewRequired,
    this.studentId,
    required this.message,
    required this.timestamp,
  });

  /// مُنشئ مسار النجاح المعتمد
  factory BiometricVerificationResult.verified({
    required String studentId,
    required double similarityScore,
    required double configurableThreshold,
    String message = 'تم التحقق من الهوية الحيوية بنجاح',
    DateTime? timestamp,
  }) {
    return BiometricVerificationResult(
      status: BiometricVerificationStatus.verified,
      isVerified: true,
      similarityScore: similarityScore,
      configurableThreshold: configurableThreshold,
      reviewRequired: false,
      studentId: studentId,
      message: message,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  /// مُنشئ مسار عدم المطابقة (مع تفعيل المسار البديل دون غياب تلقائي)
  factory BiometricVerificationResult.unverified({
    String? studentId,
    required double similarityScore,
    required double configurableThreshold,
    String message = 'لم تتجاوز درجة التماثل عتبة القبول، يُرجى التحضير عبر رمز QR البديل',
    DateTime? timestamp,
  }) {
    return BiometricVerificationResult(
      status: BiometricVerificationStatus.unverified,
      isVerified: false,
      similarityScore: similarityScore,
      configurableThreshold: configurableThreshold,
      reviewRequired: true,
      studentId: studentId,
      message: message,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  /// مُنشئ حالات الفشل التقني والاستثناءات
  factory BiometricVerificationResult.failure({
    required BiometricVerificationStatus status,
    required String message,
    double similarityScore = 0.0,
    double configurableThreshold = 0.0,
    String? studentId,
    DateTime? timestamp,
  }) {
    return BiometricVerificationResult(
      status: status,
      isVerified: false,
      similarityScore: similarityScore,
      configurableThreshold: configurableThreshold,
      reviewRequired: true,
      studentId: studentId,
      message: message,
      timestamp: timestamp ?? DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BiometricVerificationResult &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          isVerified == other.isVerified &&
          similarityScore == other.similarityScore &&
          configurableThreshold == other.configurableThreshold &&
          studentId == other.studentId;

  @override
  int get hashCode =>
      status.hashCode ^
      isVerified.hashCode ^
      similarityScore.hashCode ^
      configurableThreshold.hashCode ^
      studentId.hashCode;

  @override
  String toString() =>
      'BiometricVerificationResult(status: $status, isVerified: $isVerified, score: $similarityScore, threshold: $configurableThreshold, reviewRequired: $reviewRequired)';
}

// ==========================================
// الاستثناءات المخصصة للتحقق الحيوي (Custom Exceptions)
// ==========================================

/// الاستثناء الأب لكافة أخطاء ومشاكل وحدة البصمة
abstract class BiometricException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const BiometricException(this.message, {this.code, this.details});

  @override
  String toString() => 'BiometricException: $message (Code: $code)';
}

/// استثناءات أخطاء المستشعر والهاردوير
class BiometricSensorException extends BiometricException {
  const BiometricSensorException(String message, {String? code, dynamic details})
      : super(message, code: code ?? 'SENSOR_ERROR', details: details);
}

/// استثناءات جودة ووضوح العينة الحيوية
class BiometricQualityException extends BiometricException {
  const BiometricQualityException(String message, {String? code, dynamic details})
      : super(message, code: code ?? 'QUALITY_ERROR', details: details);
}

/// استثناءات معالجة المعالم واستخراج المتجهات
class BiometricProcessingException extends BiometricException {
  const BiometricProcessingException(String message, {String? code, dynamic details})
      : super(message, code: code ?? 'PROCESSING_ERROR', details: details);
}

/// استثناءات التشفير وإدارة المفاتيح
class BiometricSecurityException extends BiometricException {
  const BiometricSecurityException(String message, {String? code, dynamic details})
      : super(message, code: code ?? 'SECURITY_ERROR', details: details);
}

/// استثناء عدم ضبط عتبة القبول الإدارية
class ThresholdNotConfiguredException extends BiometricException {
  const ThresholdNotConfiguredException({String? message})
      : super(
          message ?? 'عتبة القبول الإدارية للتحقق الحيوي غير محددة بالنظام',
          code: 'THRESHOLD_NOT_CONFIGURED',
        );
}
