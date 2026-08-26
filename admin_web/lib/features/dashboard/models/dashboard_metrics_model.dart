/// Model representing weekly attendance trend data point
class AttendanceTrendPoint {
  final String dayNameAr;
  final double attendanceRate;

  const AttendanceTrendPoint({
    required this.dayNameAr,
    required this.attendanceRate,
  });

  factory AttendanceTrendPoint.fromJson(Map<String, dynamic> json) {
    return AttendanceTrendPoint(
      dayNameAr: json['day']?.toString() ?? '',
      attendanceRate: (json['rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Model representing department attendance summary
class DepartmentAttendanceSummary {
  final String departmentId;
  final String departmentName;
  final int totalStudents;
  final double attendanceRate;

  const DepartmentAttendanceSummary({
    required this.departmentId,
    required this.departmentName,
    required this.totalStudents,
    required this.attendanceRate,
  });

  factory DepartmentAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return DepartmentAttendanceSummary(
      departmentId: json['department_id']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? '',
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 0,
      attendanceRate: (json['attendance_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// DashboardMetricsModel: Central Overview Metrics Data
class DashboardMetricsModel {
  final int totalStudents;
  final int totalTeachers;
  final int totalCourses;
  final int activeSessionsCount;
  final double overallAttendancePercentage;
  final int pendingManualApprovals;
  final List<AttendanceTrendPoint> weeklyTrends;
  final List<DepartmentAttendanceSummary> departmentSummaries;

  const DashboardMetricsModel({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalCourses,
    required this.activeSessionsCount,
    required this.overallAttendancePercentage,
    required this.pendingManualApprovals,
    required this.weeklyTrends,
    required this.departmentSummaries,
  });

  factory DashboardMetricsModel.fromJson(Map<String, dynamic> json) {
    return DashboardMetricsModel(
      totalStudents: (json['total_students'] as num?)?.toInt() ?? 1250,
      totalTeachers: (json['total_teachers'] as num?)?.toInt() ?? 48,
      totalCourses: (json['total_courses'] as num?)?.toInt() ?? 36,
      activeSessionsCount: (json['active_sessions_count'] as num?)?.toInt() ?? 14,
      overallAttendancePercentage:
          (json['overall_attendance_rate'] as num?)?.toDouble() ?? 91.5,
      pendingManualApprovals:
          (json['pending_manual_approvals'] as num?)?.toInt() ?? 7,
      weeklyTrends: (json['weekly_trends'] as List<dynamic>?)
              ?.map((e) => AttendanceTrendPoint.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [
            AttendanceTrendPoint(dayNameAr: 'السبت', attendanceRate: 88.0),
            AttendanceTrendPoint(dayNameAr: 'الأحد', attendanceRate: 92.5),
            AttendanceTrendPoint(dayNameAr: 'الإثنين', attendanceRate: 94.0),
            AttendanceTrendPoint(dayNameAr: 'الثلاثاء', attendanceRate: 90.0),
            AttendanceTrendPoint(dayNameAr: 'الأربعاء', attendanceRate: 93.0),
            AttendanceTrendPoint(dayNameAr: 'الخميس', attendanceRate: 89.5),
          ],
      departmentSummaries: (json['department_summaries'] as List<dynamic>?)
              ?.map((e) => DepartmentAttendanceSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [
            DepartmentAttendanceSummary(
              departmentId: 'dept-01',
              departmentName: 'علوم الحاسوب',
              totalStudents: 420,
              attendanceRate: 93.2,
            ),
            DepartmentAttendanceSummary(
              departmentId: 'dept-02',
              departmentName: 'نظم المعلومات',
              totalStudents: 380,
              attendanceRate: 90.8,
            ),
            DepartmentAttendanceSummary(
              departmentId: 'dept-03',
              departmentName: 'تقنية المعلومات',
              totalStudents: 450,
              attendanceRate: 91.6,
            ),
          ],
    );
  }
}
