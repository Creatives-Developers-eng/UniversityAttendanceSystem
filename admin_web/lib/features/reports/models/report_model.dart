/// Supported Academic Report Types
enum ReportType {
  courseSummary,
  absenceWarningsDebarment,
  studentAttendanceRecord,
  departmentAttendance,
  teacherCommitment,
}

extension ReportTypeExtension on ReportType {
  String get titleArabic {
    switch (this) {
      case ReportType.courseSummary:
        return 'تقرير ملخص حضور المقرر والشعب';
      case ReportType.absenceWarningsDebarment:
        return 'كشف الحرمان والطلاب المهددين بالحرمان';
      case ReportType.studentAttendanceRecord:
        return 'كشف السجل الفردي للطالب';
      case ReportType.departmentAttendance:
        return 'تقرير الحضور العام للقسم العلمي';
      case ReportType.teacherCommitment:
        return 'تقرير التزام الأساتذة والجلسات المنفذة';
    }
  }

  String get code {
    switch (this) {
      case ReportType.courseSummary:
        return 'COURSE_SUMMARY';
      case ReportType.absenceWarningsDebarment:
        return 'ABSENCE_DEBARMENT';
      case ReportType.studentAttendanceRecord:
        return 'STUDENT_RECORD';
      case ReportType.departmentAttendance:
        return 'DEPARTMENT_SUMMARY';
      case ReportType.teacherCommitment:
        return 'TEACHER_COMMITMENT';
    }
  }
}

/// Filter parameters for generating academic reports
class ReportFilterModel {
  final ReportType reportType;
  final String? departmentId;
  final String? courseId;
  final String? sectionId;
  final String? studentNumber;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool includeExcused;

  const ReportFilterModel({
    required this.reportType,
    this.departmentId,
    this.courseId,
    this.sectionId,
    this.studentNumber,
    this.startDate,
    this.endDate,
    this.includeExcused = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'report_type': reportType.code,
      if (departmentId != null) 'department_id': departmentId,
      if (courseId != null) 'course_id': courseId,
      if (sectionId != null) 'section_id': sectionId,
      if (studentNumber != null) 'student_number': studentNumber,
      if (startDate != null) 'start_date': startDate!.toIso8601String(),
      if (endDate != null) 'end_date': endDate!.toIso8601String(),
      'include_excused': includeExcused,
    };
  }
}

/// Row item in a compiled report
class ReportRowItem {
  final String studentNumber;
  final String studentName;
  final String courseName;
  final String sectionName;
  final int totalSessions;
  final int presentCount;
  final int absentCount;
  final int excusedCount;
  final double attendanceRate; // 0.0 - 1.0
  final double absenceRate; // 0.0 - 1.0
  final String debarmentStatus; // 'SAFE', 'WARNING', 'DEBARRED'

  const ReportRowItem({
    required this.studentNumber,
    required this.studentName,
    required this.courseName,
    required this.sectionName,
    required this.totalSessions,
    required this.presentCount,
    required this.absentCount,
    required this.excusedCount,
    required this.attendanceRate,
    required this.absenceRate,
    this.debarmentStatus = 'SAFE',
  });

  bool get isSafe => debarmentStatus == 'SAFE';
  bool get isWarning => debarmentStatus == 'WARNING';
  bool get isDebarred => debarmentStatus == 'DEBARRED';

  String get debarmentStatusArabic {
    switch (debarmentStatus.toUpperCase()) {
      case 'DEBARRED':
        return 'محروم رسمياً (حرمان)';
      case 'WARNING':
        return 'إنذار حرمان (> 15%)';
      case 'SAFE':
      default:
        return 'منتظم (آمن)';
    }
  }

  factory ReportRowItem.fromJson(Map<String, dynamic> json) {
    final total = json['total_sessions'] as int? ?? 1;
    final present = json['present_count'] as int? ?? 0;
    final absent = json['absent_count'] as int? ?? 0;
    final excused = json['excused_count'] as int? ?? 0;
    final attRate = json['attendance_rate'] != null
        ? (json['attendance_rate'] as num).toDouble()
        : (total > 0 ? present / total : 0.0);
    final absRate = json['absence_rate'] != null
        ? (json['absence_rate'] as num).toDouble()
        : (total > 0 ? absent / total : 0.0);

    String status = 'SAFE';
    if (absRate >= 0.25) {
      status = 'DEBARRED';
    } else if (absRate >= 0.15) {
      status = 'WARNING';
    }

    return ReportRowItem(
      studentNumber: json['student_number']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? json['full_name']?.toString() ?? '',
      courseName: json['course_name']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? '',
      totalSessions: total,
      presentCount: present,
      absentCount: absent,
      excusedCount: excused,
      attendanceRate: attRate,
      absenceRate: absRate,
      debarmentStatus: json['debarment_status']?.toString().toUpperCase() ?? status,
    );
  }
}
