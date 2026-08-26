/// Model for Deanship Staff & Administrative Users
class AdminStaffUser {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String role; // 'SUPER_ADMIN', 'DEANSHIP_OFFICER', 'REGISTRAR', 'AUDITOR'
  final bool isActive;
  final DateTime createdAt;

  const AdminStaffUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    required this.role,
    this.isActive = true,
    required this.createdAt,
  });

  String get roleArabic {
    switch (role) {
      case 'SUPER_ADMIN':
        return 'مدير نظام كامل (Super Admin)';
      case 'DEANSHIP_OFFICER':
        return 'مشرف شؤون العمادة';
      case 'REGISTRAR':
        return 'مسجل الكلية وتوليد الرموز';
      case 'AUDITOR':
        return 'مدقق سجلات الحضور فقط';
      default:
        return role;
    }
  }

  AdminStaffUser copyWith({
    String? id,
    String? username,
    String? fullName,
    String? email,
    String? role,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return AdminStaffUser(
      id: id ?? this.id,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Global University & System Branding Settings Model
class SystemSettingsModel {
  final String universityName;
  final String collegeName;
  final String systemSubtitle;
  final String currentAcademicYear;
  final String deanshipEmail;
  final String deanshipPhone;
  final List<AdminStaffUser> staffUsers;

  const SystemSettingsModel({
    this.universityName = 'جامعة المستقبل',
    this.collegeName = 'كلية علوم الحاسوب وتقنية المعلومات',
    this.systemSubtitle = 'نظام الحضور والتحضير الذكي',
    this.currentAcademicYear = '2025-2026',
    this.deanshipEmail = 'admin@university.edu',
    this.deanshipPhone = '+967 770 000 000',
    this.staffUsers = const [],
  });

  SystemSettingsModel copyWith({
    String? universityName,
    String? collegeName,
    String? systemSubtitle,
    String? currentAcademicYear,
    String? deanshipEmail,
    String? deanshipPhone,
    List<AdminStaffUser>? staffUsers,
  }) {
    return SystemSettingsModel(
      universityName: universityName ?? this.universityName,
      collegeName: collegeName ?? this.collegeName,
      systemSubtitle: systemSubtitle ?? this.systemSubtitle,
      currentAcademicYear: currentAcademicYear ?? this.currentAcademicYear,
      deanshipEmail: deanshipEmail ?? this.deanshipEmail,
      deanshipPhone: deanshipPhone ?? this.deanshipPhone,
      staffUsers: staffUsers ?? this.staffUsers,
    );
  }
}
