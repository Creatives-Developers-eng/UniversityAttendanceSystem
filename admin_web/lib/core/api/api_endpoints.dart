/// API Endpoints Registry for Admin Web Dashboard
/// Complies strictly with API_SPECIFICATION.md and NestJS Central API /api/v1/ contract
class ApiEndpoints {
  ApiEndpoints._();

  /// Default Base URL for Central NestJS REST API
  static String baseUrl = 'http://localhost:3000/api/v1';

  // ----------------------------------------------------
  // 1. Authentication Endpoints
  // ----------------------------------------------------
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // ----------------------------------------------------
  // 2. Academic Structure Endpoints
  // ----------------------------------------------------
  static const String departments = '/departments';
  static String departmentDetails(String id) => '/departments/$id';

  static const String academicYears = '/academic-years';
  static String academicYearDetails(String id) => '/academic-years/$id';

  static const String semesters = '/semesters';
  static String semesterDetails(String id) => '/semesters/$id';

  static const String courses = '/courses';
  static String courseDetails(String id) => '/courses/$id';

  static const String sections = '/sections';
  static String sectionDetails(String id) => '/sections/$id';

  // ----------------------------------------------------
  // 3. User Management Endpoints
  // ----------------------------------------------------
  static const String students = '/students';
  static String studentDetails(String id) => '/students/$id';
  static const String studentsBatchImport = '/students/batch-import';
  static String studentImages(String id) => '/students/$id/images';

  static const String teachers = '/teachers';
  static String teacherDetails(String id) => '/teachers/$id';

  static const String delegates = '/delegates';
  static String delegateDetails(String id) => '/delegates/$id';

  // ----------------------------------------------------
  // 4. Assignments & Security Endpoints
  // ----------------------------------------------------
  static const String teacherAssignments = '/assignments/teachers';
  static const String delegateAssignments = '/assignments/delegates';
  static const String activationCodes = '/activation-codes';
  static const String bindDevice = '/devices/bind';
  static const String enrollments = '/enrollments';
  static const String permissions = '/permissions';
  static const String roles = '/roles';

  // ----------------------------------------------------
  // 5. Attendance, Reports & Audit Logs Endpoints
  // ----------------------------------------------------
  static const String sessions = '/sessions';
  static String sessionDetails(String id) => '/sessions/$id';
  static const String attendanceRecords = '/attendance/records';
  static const String manualAttendanceApprovals = '/attendance/manual-approvals';
  static String approveManualAttendance(String id) => '/attendance/manual-approvals/$id/approve';
  static String rejectManualAttendance(String id) => '/attendance/manual-approvals/$id/reject';
  static const String reportsExport = '/reports/export';
  static const String auditLogs = '/audit-logs';
  static const String sync = '/sync';
}
