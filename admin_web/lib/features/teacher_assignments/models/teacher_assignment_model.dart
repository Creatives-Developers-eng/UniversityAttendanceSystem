/// Model representing a Teacher-to-Section Teaching Assignment
class TeacherAssignmentModel {
  final String id;
  final String teacherId;
  final String teacherNumber;
  final String teacherName;
  final String academicTitle;
  final String sectionId;
  final String sectionName;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String departmentName;
  final String academicYear;
  final String semesterName;
  final String teachingRole; // 'PRIMARY', 'ASSISTANT', 'CO_LECTURER'
  final bool isCoordinator;
  final bool isActive;
  final DateTime assignedAt;

  const TeacherAssignmentModel({
    required this.id,
    required this.teacherId,
    required this.teacherNumber,
    required this.teacherName,
    this.academicTitle = 'أستاذ مساعد',
    required this.sectionId,
    required this.sectionName,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.departmentName = 'علوم الحاسوب',
    this.academicYear = '2025/2026',
    this.semesterName = 'الفصل الدراسي الأول',
    this.teachingRole = 'PRIMARY',
    this.isCoordinator = false,
    this.isActive = true,
    required this.assignedAt,
  });

  bool get isPrimary => teachingRole == 'PRIMARY';
  bool get isAssistant => teachingRole == 'ASSISTANT';
  bool get isCoLecturer => teachingRole == 'CO_LECTURER';

  String get teachingRoleArabic {
    switch (teachingRole.toUpperCase()) {
      case 'PRIMARY':
        return 'أستاذ رئيسي (نظري)';
      case 'ASSISTANT':
        return 'معيد / مشرف عملي';
      case 'CO_LECTURER':
        return 'محاضر مشارك';
      default:
        return teachingRole;
    }
  }

  factory TeacherAssignmentModel.fromJson(Map<String, dynamic> json) {
    return TeacherAssignmentModel(
      id: json['id']?.toString() ?? '',
      teacherId: json['teacher_id']?.toString() ?? '',
      teacherNumber: json['teacher_number']?.toString() ?? '',
      teacherName: json['teacher_name']?.toString() ?? json['full_name']?.toString() ?? '',
      academicTitle: json['academic_title']?.toString() ?? 'أستاذ مساعد',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? 'شعبة 01',
      courseId: json['course_id']?.toString() ?? '',
      courseCode: json['course_code']?.toString() ?? 'CS401',
      courseName: json['course_name']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      academicYear: json['academic_year']?.toString() ?? '2025/2026',
      semesterName: json['semester_name']?.toString() ?? 'الفصل الأول',
      teachingRole: json['teaching_role']?.toString().toUpperCase() ?? 'PRIMARY',
      isCoordinator: json['is_coordinator'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      assignedAt: json['assigned_at'] != null
          ? DateTime.tryParse(json['assigned_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'teacher_number': teacherNumber,
      'teacher_name': teacherName,
      'academic_title': academicTitle,
      'section_id': sectionId,
      'section_name': sectionName,
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'department_name': departmentName,
      'academic_year': academicYear,
      'semester_name': semesterName,
      'teaching_role': teachingRole,
      'is_coordinator': isCoordinator,
      'is_active': isActive,
      'assigned_at': assignedAt.toIso8601String(),
    };
  }

  TeacherAssignmentModel copyWith({
    String? id,
    String? teacherId,
    String? teacherNumber,
    String? teacherName,
    String? academicTitle,
    String? sectionId,
    String? sectionName,
    String? courseId,
    String? courseCode,
    String? courseName,
    String? departmentName,
    String? academicYear,
    String? semesterName,
    String? teachingRole,
    bool? isCoordinator,
    bool? isActive,
    DateTime? assignedAt,
  }) {
    return TeacherAssignmentModel(
      id: id ?? this.id,
      teacherId: teacherId ?? this.teacherId,
      teacherNumber: teacherNumber ?? this.teacherNumber,
      teacherName: teacherName ?? this.teacherName,
      academicTitle: academicTitle ?? this.academicTitle,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      departmentName: departmentName ?? this.departmentName,
      academicYear: academicYear ?? this.academicYear,
      semesterName: semesterName ?? this.semesterName,
      teachingRole: teachingRole ?? this.teachingRole,
      isCoordinator: isCoordinator ?? this.isCoordinator,
      isActive: isActive ?? this.isActive,
      assignedAt: assignedAt ?? this.assignedAt,
    );
  }
}
