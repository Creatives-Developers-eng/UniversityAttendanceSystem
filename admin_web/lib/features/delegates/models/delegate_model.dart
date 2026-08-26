/// Model representing a Class/Section Student Delegate Assignment
class DelegateModel {
  final String id;
  final String studentId;
  final String studentNumber;
  final String fullName;
  final String sectionId;
  final String sectionName;
  final String courseId;
  final String courseName;
  final String departmentName;
  final String? boundDeviceModel;
  final bool canHostSessions;
  final bool isActive;
  final DateTime? assignedAt;

  const DelegateModel({
    required this.id,
    required this.studentId,
    required this.studentNumber,
    required this.fullName,
    required this.sectionId,
    required this.sectionName,
    required this.courseId,
    required this.courseName,
    this.departmentName = 'علوم الحاسوب',
    this.boundDeviceModel,
    this.canHostSessions = true,
    this.isActive = true,
    this.assignedAt,
  });

  factory DelegateModel.fromJson(Map<String, dynamic> json) {
    return DelegateModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['student_name']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      courseName: json['course_name']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      boundDeviceModel: json['bound_device_model']?.toString(),
      canHostSessions: json['can_host_sessions'] as bool? ?? true,
      isActive: json['is_active'] as bool? ?? true,
      assignedAt: json['assigned_at'] != null
          ? DateTime.tryParse(json['assigned_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_number': studentNumber,
      'full_name': fullName,
      'section_id': sectionId,
      'section_name': sectionName,
      'course_id': courseId,
      'course_name': courseName,
      'department_name': departmentName,
      'bound_device_model': boundDeviceModel,
      'can_host_sessions': canHostSessions,
      'is_active': isActive,
      'assigned_at': assignedAt?.toIso8601String(),
    };
  }

  DelegateModel copyWith({
    String? id,
    String? studentId,
    String? studentNumber,
    String? fullName,
    String? sectionId,
    String? sectionName,
    String? courseId,
    String? courseName,
    String? departmentName,
    String? boundDeviceModel,
    bool? canHostSessions,
    bool? isActive,
    DateTime? assignedAt,
  }) {
    return DelegateModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      departmentName: departmentName ?? this.departmentName,
      boundDeviceModel: boundDeviceModel ?? this.boundDeviceModel,
      canHostSessions: canHostSessions ?? this.canHostSessions,
      isActive: isActive ?? this.isActive,
      assignedAt: assignedAt ?? this.assignedAt,
    );
  }
}
