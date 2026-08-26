/// Model representing an Academic Section Delegate Assignment
class DelegateAssignmentModel {
  final String id;
  final String delegateId;
  final String studentNumber;
  final String studentName;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String sectionId;
  final String sectionName;
  final String departmentName;
  final bool isPrimaryDelegate;
  final bool canHostOfflineSession;
  final bool hardwareBound;
  final String? boundDeviceId;
  final String? boundDeviceName;
  final bool isActive;
  final DateTime assignedAt;

  const DelegateAssignmentModel({
    required this.id,
    required this.delegateId,
    required this.studentNumber,
    required this.studentName,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.sectionId,
    required this.sectionName,
    this.departmentName = 'علوم الحاسوب',
    this.isPrimaryDelegate = true,
    this.canHostOfflineSession = true,
    this.hardwareBound = true,
    this.boundDeviceId,
    this.boundDeviceName,
    this.isActive = true,
    required this.assignedAt,
  });

  String get roleArabic => isPrimaryDelegate ? 'مندوب رئيسي' : 'مندوب مساعد';

  factory DelegateAssignmentModel.fromJson(Map<String, dynamic> json) {
    return DelegateAssignmentModel(
      id: json['id']?.toString() ?? '',
      delegateId: json['delegate_id']?.toString() ?? json['student_id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? json['full_name']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? '',
      courseCode: json['course_code']?.toString() ?? 'CS401',
      courseName: json['course_name']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? 'شعبة 01',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      isPrimaryDelegate: json['is_primary_delegate'] as bool? ?? true,
      canHostOfflineSession: json['can_host_offline_session'] as bool? ?? true,
      hardwareBound: json['hardware_bound'] as bool? ?? false,
      boundDeviceId: json['bound_device_id']?.toString(),
      boundDeviceName: json['bound_device_name']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      assignedAt: json['assigned_at'] != null
          ? DateTime.tryParse(json['assigned_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'delegate_id': delegateId,
      'student_number': studentNumber,
      'student_name': studentName,
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'section_id': sectionId,
      'section_name': sectionName,
      'department_name': departmentName,
      'is_primary_delegate': isPrimaryDelegate,
      'can_host_offline_session': canHostOfflineSession,
      'hardware_bound': hardwareBound,
      'bound_device_id': boundDeviceId,
      'bound_device_name': boundDeviceName,
      'is_active': isActive,
      'assigned_at': assignedAt.toIso8601String(),
    };
  }

  DelegateAssignmentModel copyWith({
    String? id,
    String? delegateId,
    String? studentNumber,
    String? studentName,
    String? courseId,
    String? courseCode,
    String? courseName,
    String? sectionId,
    String? sectionName,
    String? departmentName,
    bool? isPrimaryDelegate,
    bool? canHostOfflineSession,
    bool? hardwareBound,
    String? boundDeviceId,
    String? boundDeviceName,
    bool? isActive,
    DateTime? assignedAt,
  }) {
    return DelegateAssignmentModel(
      id: id ?? this.id,
      delegateId: delegateId ?? this.delegateId,
      studentNumber: studentNumber ?? this.studentNumber,
      studentName: studentName ?? this.studentName,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      departmentName: departmentName ?? this.departmentName,
      isPrimaryDelegate: isPrimaryDelegate ?? this.isPrimaryDelegate,
      canHostOfflineSession: canHostOfflineSession ?? this.canHostOfflineSession,
      hardwareBound: hardwareBound ?? this.hardwareBound,
      boundDeviceId: boundDeviceId ?? this.boundDeviceId,
      boundDeviceName: boundDeviceName ?? this.boundDeviceName,
      isActive: isActive ?? this.isActive,
      assignedAt: assignedAt ?? this.assignedAt,
    );
  }
}
