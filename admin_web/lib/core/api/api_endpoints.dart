/// API Endpoints Constants matching API_SPECIFICATION.md
class ApiEndpoints {
  // Base Configuration
  static const String defaultBaseUrl = 'http://localhost:3000';
  static const String apiVersionPrefix = '/api/v1';

  // Authentication & Session
  static const String authAdminLogin = '$apiVersionPrefix/auth/admin/login';
  static const String authRefreshToken = '$apiVersionPrefix/auth/refresh';
  static const String authLogout = '$apiVersionPrefix/auth/logout';
  static const String authProfile = '$apiVersionPrefix/auth/profile';

  // Academic Structures
  static const String departments = '$apiVersionPrefix/departments';
  static const String academicYears = '$apiVersionPrefix/academic-years';
  static const String academicYearCurrent = '$apiVersionPrefix/academic-years/current';
  static const String semesters = '$apiVersionPrefix/semesters';
  static const String semesterCurrent = '$apiVersionPrefix/semesters/current';
  static const String courses = '$apiVersionPrefix/courses';
  static const String sections = '$apiVersionPrefix/sections';

  // Users & Staff
  static const String students = '$apiVersionPrefix/students';
  static const String teachers = '$apiVersionPrefix/teachers';
  static const String delegates = '$apiVersionPrefix/delegates';
  static const String activationCodes = '$apiVersionPrefix/activation-codes';

  // Enrollments & Assignments
  static const String enrollments = '$apiVersionPrefix/enrollments';
  static const String teacherAssignments = '$apiVersionPrefix/teacher-assignments';
  static const String delegateAssignments = '$apiVersionPrefix/delegate-assignments';

  // Sessions & Attendance
  static const String sessions = '$apiVersionPrefix/sessions';
  static const String attendanceRecords = '$apiVersionPrefix/attendance/records';
  static const String manualApprovals = '$apiVersionPrefix/attendance/manual-approvals';

  // Metrics, Reports & Audit
  static const String dashboardMetrics = '$apiVersionPrefix/dashboard/metrics';
  static const String reports = '$apiVersionPrefix/reports';
  static const String auditLogs = '$apiVersionPrefix/audit/logs';
  static const String rolesPermissions = '$apiVersionPrefix/roles-permissions';
}
