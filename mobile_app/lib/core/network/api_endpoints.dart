/// Centralized REST API Endpoints according to API_SPECIFICATION.md
abstract class ApiEndpoints {
  // Base configuration — use Wi-Fi IP for physical devices, localhost for emulator
  // Physical device: 'http://192.168.8.49:3000'
  // Android emulator: 'http://10.0.2.2:3000'
  // Web / desktop:    'http://localhost:3000'
  static const String defaultBaseUrl = 'http://192.168.8.49:3000';
  static const String apiVersion = '/api/v1';

  // 1. Authentication Endpoints
  static const String login = '$apiVersion/auth/login';
  static const String refresh = '$apiVersion/auth/refresh';
  static const String logout = '$apiVersion/auth/logout';

  // 2. Users Management
  static const String users = '$apiVersion/users';

  // 3. Students
  static const String students = '$apiVersion/students';

  // 4. Teachers
  static const String teachers = '$apiVersion/teachers';

  // 5. Delegates
  static const String delegates = '$apiVersion/delegates';

  // 6. Departments & Academic Structure
  static const String departments = '$apiVersion/departments';
  static const String academicYears = '$apiVersion/academic-years';
  static const String semesters = '$apiVersion/semesters';
  static const String courses = '$apiVersion/courses';
  static const String sections = '$apiVersion/sections';
  static const String enrollments = '$apiVersion/enrollments';

  // 7. Devices & Activation
  static const String deviceActivationCode = '$apiVersion/devices/activation-code';
  static const String deviceBind = '$apiVersion/devices/bind';

  // 8. Sessions & Attendance
  static const String sessions = '$apiVersion/sessions';
  static const String manualAttendance = '$apiVersion/attendance/manual';
  static const String syncBatch = '$apiVersion/sync';

  // 9. Reports & Audits
  static const String attendanceReports = '$apiVersion/reports/attendance';
  static const String auditLogs = '$apiVersion/audit-logs';
}
