/// Centralized Named Routes for the Smart University Attendance System
abstract class AppRoutes {
  /// Initial Entry & Auth Gate Route
  static const String initial = '/';

  /// Device Activation & Code Verification Route
  static const String activation = '/activation';

  /// Student Role Dashboard Route
  static const String studentHome = '/student/home';

  /// Student QR Scanning & Attendance Route
  static const String studentScan = '/student/scan';

  /// Student History & Deprivation Reports Route
  static const String studentHistory = '/student/history';

  /// Delegate Role Dashboard Route
  static const String delegateHome = '/delegate/home';

  /// Delegate Active Local Session & QR Broadcast Route
  static const String delegateSession = '/delegate/session';

  /// Practical Teacher Dashboard Route
  static const String practicalTeacherHome = '/practical-teacher/home';

  /// Theoretical Teacher Dashboard Route
  static const String theoreticalTeacherHome = '/theoretical-teacher/home';

  /// Manual Attendance Approval Route
  static const String manualAttendance = '/attendance/manual';

  /// User Profile & Settings Route
  static const String profile = '/profile';
}
