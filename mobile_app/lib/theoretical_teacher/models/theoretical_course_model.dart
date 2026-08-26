/// Theoretical Course Model for Academic Staff
class TheoreticalCourseModel {
  final String courseId;
  final String courseCode;
  final String courseTitle;
  final String sectionNumber;
  final String departmentName;
  final String hallName;
  final int totalStudents;
  final int totalLecturesGiven;
  final double averageAttendanceRate;
  final int warningCount;
  final int deprivedCount;

  const TheoreticalCourseModel({
    required this.courseId,
    required this.courseCode,
    required this.courseTitle,
    required this.sectionNumber,
    required this.departmentName,
    required this.hallName,
    required this.totalStudents,
    required this.totalLecturesGiven,
    required this.averageAttendanceRate,
    this.warningCount = 0,
    this.deprivedCount = 0,
  });

  bool get hasDeprivationAlerts => (warningCount + deprivedCount) > 0;

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'course_code': courseCode,
      'course_title': courseTitle,
      'section_number': sectionNumber,
      'department_name': departmentName,
      'hall_name': hallName,
      'total_students': totalStudents,
      'total_lectures_given': totalLecturesGiven,
      'average_attendance_rate': averageAttendanceRate,
      'warning_count': warningCount,
      'deprived_count': deprivedCount,
    };
  }

  factory TheoreticalCourseModel.fromJson(Map<String, dynamic> json) {
    return TheoreticalCourseModel(
      courseId: json['course_id'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '01',
      departmentName: json['department_name'] as String? ?? 'هندسة البرمجيات',
      hallName: json['hall_name'] as String? ?? 'مدرج A',
      totalStudents: json['total_students'] as int? ?? 0,
      totalLecturesGiven: json['total_lectures_given'] as int? ?? 0,
      averageAttendanceRate: (json['average_attendance_rate'] as num?)?.toDouble() ?? 0.0,
      warningCount: json['warning_count'] as int? ?? 0,
      deprivedCount: json['deprived_count'] as int? ?? 0,
    );
  }
}
