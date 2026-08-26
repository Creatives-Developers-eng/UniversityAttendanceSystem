/// Official System User Roles based on PROJECT_ROLES.md & API_SPECIFICATION.md
enum UserRole {
  /// الطالب الجامعي المسجل في الشعب والمقررات
  student('STUDENT', 'طالب'),

  /// المندوب المعتمد المفوض باستضافة جلسات الحضور بدون إنترنت
  delegate('DELEGATE', 'مندوب'),

  /// أستاذ المقرر للدروس والأنشطة المعملية والعملية
  practicalTeacher('PRACTICAL_TEACHER', 'أستاذ عملي'),

  /// أستاذ المقرر للدروس النظرية والإشراف الأكاديمي
  theoreticalTeacher('THEORETICAL_TEACHER', 'أستاذ نظري'),

  /// مدير النظام ومسؤول الشؤون الأكاديمية
  admin('ADMIN', 'مسؤول النظام');

  final String code;
  final String arabicTitle;

  const UserRole(this.code, this.arabicTitle);

  static UserRole fromCode(String code) {
    return UserRole.values.firstWhere(
      (e) => e.code.toUpperCase() == code.toUpperCase(),
      orElse: () => UserRole.student,
    );
  }
}
