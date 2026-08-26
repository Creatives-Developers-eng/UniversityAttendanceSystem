import 'dart:convert';
import 'dart:typed_data';

/// Immutable encrypted biometric template model stored in repository / database
/// Aligned with biometric_templates table specification
class BiometricTemplate {
  /// Unique template UUID
  final String templateId;

  /// Student ID to whom this template belongs
  final String studentId;

  /// Modality: 'FACE' | 'IRIS' | 'MULTIMODAL'
  final String modality;

  /// Version of the extraction & encryption algorithm (e.g. 'v1.0')
  final String algorithmVersion;

  /// Encrypted binary representation of the feature vector (Base64)
  final String encryptedTemplateData;

  /// SHA-256 cryptographic hash of the raw template for fast integrity verification
  final String templateHash;

  /// Quality score of the sample used to generate this template (0.0 to 1.0)
  final double qualityScore;

  /// Timestamp when the template was enrolled/created
  final DateTime createdAt;

  /// Optional IV / Nonce used during AES encryption
  final String? initializationVector;

  const BiometricTemplate({
    required this.templateId,
    required this.studentId,
    this.modality = 'MULTIMODAL',
    this.algorithmVersion = 'v1.0',
    required this.encryptedTemplateData,
    required this.templateHash,
    required this.qualityScore,
    required this.createdAt,
    this.initializationVector,
  });

  /// Whether the template hash conforms to SHA-256 (64 hex chars)
  bool get hasValidHashFormat =>
      templateHash.length == 64 && RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(templateHash);

  Map<String, dynamic> toJson() => {
        'template_id': templateId,
        'student_id': studentId,
        'modality': modality,
        'algorithm_version': algorithmVersion,
        'encrypted_template_data': encryptedTemplateData,
        'template_hash': templateHash,
        'quality_score': qualityScore,
        'created_at': createdAt.toIso8601String(),
        if (initializationVector != null) 'iv': initializationVector,
      };

  factory BiometricTemplate.fromJson(Map<String, dynamic> json) {
    return BiometricTemplate(
      templateId: json['template_id'] as String,
      studentId: json['student_id'] as String,
      modality: json['modality'] as String? ?? 'MULTIMODAL',
      algorithmVersion: json['algorithm_version'] as String? ?? 'v1.0',
      encryptedTemplateData: json['encrypted_template_data'] as String,
      templateHash: json['template_hash'] as String,
      qualityScore: (json['quality_score'] as num?)?.toDouble() ?? 1.0,
      createdAt: DateTime.parse(json['created_at'] as String),
      initializationVector: json['iv'] as String?,
    );
  }

  Uint8List get encryptedBytes => base64Decode(encryptedTemplateData);

  @override
  String toString() =>
      'BiometricTemplate(id: $templateId, student: $studentId, mod: $modality, hash: ${templateHash.substring(0, 8)}...)';
}
