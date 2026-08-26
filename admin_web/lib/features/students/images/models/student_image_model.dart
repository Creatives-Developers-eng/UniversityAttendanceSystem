/// Biometric Face Reference Image Status
enum ImageStatus {
  enrolled,
  missing,
  rejected,
  pendingReview,
}

/// Model representing a Student's Biometric Reference Image and Quality Assessment
class StudentImageModel {
  final String studentId;
  final String studentNumber;
  final String fullName;
  final String departmentName;
  final String? imageUrl;
  final double qualityScore; // 0.0 to 1.0 (e.g. 0.95 = 95%)
  final bool hasFaceDetected;
  final bool hasMultipleFaces;
  final bool isLightingAdequate;
  final bool isCentered;
  final ImageStatus status;
  final DateTime? enrolledAt;

  const StudentImageModel({
    required this.studentId,
    required this.studentNumber,
    required this.fullName,
    required this.departmentName,
    this.imageUrl,
    this.qualityScore = 0.0,
    this.hasFaceDetected = false,
    this.hasMultipleFaces = false,
    this.isLightingAdequate = false,
    this.isCentered = false,
    this.status = ImageStatus.missing,
    this.enrolledAt,
  });

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
  bool get isCompliant =>
      hasFaceDetected && !hasMultipleFaces && isLightingAdequate && isCentered && qualityScore >= 0.75;
  int get qualityPercentage => (qualityScore * 100).round();

  String get statusArabic {
    switch (status) {
      case ImageStatus.enrolled:
        return 'معتمدة';
      case ImageStatus.missing:
        return 'غير مسجلة';
      case ImageStatus.rejected:
        return 'مرفوضة / غير مطابقة';
      case ImageStatus.pendingReview:
        return 'قيد المراجعة';
    }
  }

  factory StudentImageModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString().toLowerCase();
    ImageStatus st = ImageStatus.missing;
    if (statusStr == 'enrolled') st = ImageStatus.enrolled;
    if (statusStr == 'rejected') st = ImageStatus.rejected;
    if (statusStr == 'pending_review' || statusStr == 'pending') st = ImageStatus.pendingReview;

    return StudentImageModel(
      studentId: json['student_id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      imageUrl: json['image_url']?.toString(),
      qualityScore: (json['quality_score'] as num?)?.toDouble() ?? 0.0,
      hasFaceDetected: json['has_face_detected'] as bool? ?? false,
      hasMultipleFaces: json['has_multiple_faces'] as bool? ?? false,
      isLightingAdequate: json['is_lighting_adequate'] as bool? ?? false,
      isCentered: json['is_centered'] as bool? ?? false,
      status: st,
      enrolledAt: json['enrolled_at'] != null
          ? DateTime.tryParse(json['enrolled_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_number': studentNumber,
      'full_name': fullName,
      'department_name': departmentName,
      'image_url': imageUrl,
      'quality_score': qualityScore,
      'has_face_detected': hasFaceDetected,
      'has_multiple_faces': hasMultipleFaces,
      'is_lighting_adequate': isLightingAdequate,
      'is_centered': isCentered,
      'status': status.name,
      'enrolled_at': enrolledAt?.toIso8601String(),
    };
  }

  StudentImageModel copyWith({
    String? studentId,
    String? studentNumber,
    String? fullName,
    String? departmentName,
    String? imageUrl,
    double? qualityScore,
    bool? hasFaceDetected,
    bool? hasMultipleFaces,
    bool? isLightingAdequate,
    bool? isCentered,
    ImageStatus? status,
    DateTime? enrolledAt,
  }) {
    return StudentImageModel(
      studentId: studentId ?? this.studentId,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      departmentName: departmentName ?? this.departmentName,
      imageUrl: imageUrl ?? this.imageUrl,
      qualityScore: qualityScore ?? this.qualityScore,
      hasFaceDetected: hasFaceDetected ?? this.hasFaceDetected,
      hasMultipleFaces: hasMultipleFaces ?? this.hasMultipleFaces,
      isLightingAdequate: isLightingAdequate ?? this.isLightingAdequate,
      isCentered: isCentered ?? this.isCentered,
      status: status ?? this.status,
      enrolledAt: enrolledAt ?? this.enrolledAt,
    );
  }
}
