/// Status of a student's enrollment in a course section
enum EnrollmentStatus {
  active,
  dropped,
  suspended,
}

/// Model representing a Student Enrollment in a Course Section
class EnrollmentModel {
  final String id;
  final String studentId;
  final String studentNumber;
  final String studentName;
  final String sectionId;
  final String sectionName;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String departmentName;
  final String academicYear;
  final String semesterName;
  final EnrollmentStatus status;
  final DateTime enrolledAt;

  const EnrollmentModel({
    required this.id,
    required this.studentId,
    required this.studentNumber,
    required this.studentName,
    required this.sectionId,
    required this.sectionName,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.departmentName = 'علوم الحاسوب',
    this.academicYear = '2025/2026',
    this.semesterName = 'الفصل الدراسي الأول',
    this.status = EnrollmentStatus.active,
    required this.enrolledAt,
  });

  bool get isActive => status == EnrollmentStatus.active;
  bool get isDropped => status == EnrollmentStatus.dropped;
  bool get isSuspended => status == EnrollmentStatus.suspended;

  String get statusArabic {
    switch (status) {
      case EnrollmentStatus.active:
        return 'مسجل ونشط';
      case EnrollmentStatus.dropped:
        return 'منسحب';
      case EnrollmentStatus.suspended:
        return 'موقوف';
    }
  }

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    EnrollmentStatus parseStatus(String? raw) {
      switch (raw?.toUpperCase()) {
        case 'DROPPED':
          return EnrollmentStatus.dropped;
        case 'SUSPENDED':
          return EnrollmentStatus.suspended;
        case 'ACTIVE':
        default:
          return EnrollmentStatus.active;
      }
    }

    return EnrollmentModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? json['full_name']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? 'شعبة 01',
      courseId: json['course_id']?.toString() ?? '',
      courseCode: json['course_code']?.toString() ?? 'CS401',
      courseName: json['course_name']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      academicYear: json['academic_year']?.toString() ?? '2025/2026',
      semesterName: json['semester_name']?.toString() ?? 'الفصل الأول',
      status: parseStatus(json['status']?.toString()),
      enrolledAt: json['enrolled_at'] != null
          ? DateTime.tryParse(json['enrolled_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_number': studentNumber,
      'student_name': studentName,
      'section_id': sectionId,
      'section_name': sectionName,
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'department_name': departmentName,
      'academic_year': academicYear,
      'semester_name': semesterName,
      'status': status.name.toUpperCase(),
      'enrolled_at': enrolledAt.toIso8601String(),
    };
  }

  EnrollmentModel copyWith({
    String? id,
    String? studentId,
    String? studentNumber,
    String? studentName,
    String? sectionId,
    String? sectionName,
    String? courseId,
    String? courseCode,
    String? courseName,
    String? departmentName,
    String? academicYear,
    String? semesterName,
    EnrollmentStatus? status,
    DateTime? enrolledAt,
  }) {
    return EnrollmentModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentNumber: studentNumber ?? this.studentNumber,
      studentName: studentName ?? this.studentName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      departmentName: departmentName ?? this.departmentName,
      academicYear: academicYear ?? this.academicYear,
      semesterName: semesterName ?? this.semesterName,
      status: status ?? this.status,
      enrolledAt: enrolledAt ?? this.enrolledAt,
    );
  }
}
