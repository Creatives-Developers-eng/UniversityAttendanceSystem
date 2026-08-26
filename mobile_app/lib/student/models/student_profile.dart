/// Student Profile and University Card Information Model
class StudentProfile {
  final String studentId;
  final String studentNumber;
  final String fullName;
  final String email;
  final String departmentName;
  final String facultyName;
  final String academicYear;
  final String semesterName;
  final String deviceIdentifier;
  final bool isDeviceBound;

  const StudentProfile({
    required this.studentId,
    required this.studentNumber,
    required this.fullName,
    required this.email,
    required this.departmentName,
    required this.facultyName,
    required this.academicYear,
    required this.semesterName,
    required this.deviceIdentifier,
    required this.isDeviceBound,
  });

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_number': studentNumber,
      'full_name': fullName,
      'email': email,
      'department_name': departmentName,
      'faculty_name': facultyName,
      'academic_year': academicYear,
      'semester_name': semesterName,
      'device_identifier': deviceIdentifier,
      'is_device_bound': isDeviceBound,
    };
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      studentId: json['student_id'] as String? ?? '',
      studentNumber: json['student_number'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      departmentName: json['department_name'] as String? ?? 'هندسة البرمجيات',
      facultyName: json['faculty_name'] as String? ?? 'كلية الهندسة وتكنولوجيا المعلومات',
      academicYear: json['academic_year'] as String? ?? '2025-2026',
      semesterName: json['semester_name'] as String? ?? 'الفصل الدراسي الأول',
      deviceIdentifier: json['device_identifier'] as String? ?? '',
      isDeviceBound: json['is_device_bound'] as bool? ?? true,
    );
  }
}
