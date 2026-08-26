/// Permission Categories across Academic Attendance System
enum PermissionCategory {
  academicStructure,
  usersAndSecurity,
  attendanceSessions,
  reportsAndAudit,
  mobileOperations,
}

extension PermissionCategoryExtension on PermissionCategory {
  String get titleArabic {
    switch (this) {
      case PermissionCategory.academicStructure:
        return 'الهياكل والجداول الأكاديمية';
      case PermissionCategory.usersAndSecurity:
        return 'المستخدمون والأمان والرموز';
      case PermissionCategory.attendanceSessions:
        return 'إدارة جلسات التحضير والاستثناءات';
      case PermissionCategory.reportsAndAudit:
        return 'التقارير وسجلات التدقيق';
      case PermissionCategory.mobileOperations:
        return 'عمليات تطبيق الهاتف المحمول';
    }
  }
}

/// RolePermissionEntry: Item representing a system capability, operation, and RBAC matrix access
class RolePermissionEntry {
  final String id;
  final PermissionCategory category;
  final String name;
  final String description;
  final String endpointScope;
  final bool adminAllowed;
  final bool teacherAllowed;
  final bool delegateAllowed;
  final bool studentAllowed;

  const RolePermissionEntry({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.endpointScope,
    this.adminAllowed = true,
    this.teacherAllowed = false,
    this.delegateAllowed = false,
    this.studentAllowed = false,
  });

  bool isAllowedForRole(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return adminAllowed;
      case 'TEACHER':
        return teacherAllowed;
      case 'DELEGATE':
        return delegateAllowed;
      case 'STUDENT':
        return studentAllowed;
      default:
        return false;
    }
  }

  factory RolePermissionEntry.fromJson(Map<String, dynamic> json) {
    return RolePermissionEntry(
      id: json['id']?.toString() ?? '',
      category: _parseCategory(json['category']?.toString()),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      endpointScope: json['endpoint_scope']?.toString() ?? '',
      adminAllowed: json['admin_allowed'] as bool? ?? true,
      teacherAllowed: json['teacher_allowed'] as bool? ?? false,
      delegateAllowed: json['delegate_allowed'] as bool? ?? false,
      studentAllowed: json['student_allowed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category.name,
      'name': name,
      'description': description,
      'endpoint_scope': endpointScope,
      'admin_allowed': adminAllowed,
      'teacher_allowed': teacherAllowed,
      'delegate_allowed': delegateAllowed,
      'student_allowed': studentAllowed,
    };
  }

  static PermissionCategory _parseCategory(String? val) {
    switch (val) {
      case 'academicStructure':
      case 'ACADEMIC_STRUCTURE':
        return PermissionCategory.academicStructure;
      case 'usersAndSecurity':
      case 'USERS_AND_SECURITY':
        return PermissionCategory.usersAndSecurity;
      case 'attendanceSessions':
      case 'ATTENDANCE_SESSIONS':
        return PermissionCategory.attendanceSessions;
      case 'reportsAndAudit':
      case 'REPORTS_AND_AUDIT':
        return PermissionCategory.reportsAndAudit;
      case 'mobileOperations':
      case 'MOBILE_OPERATIONS':
      default:
        return PermissionCategory.mobileOperations;
    }
  }
}
