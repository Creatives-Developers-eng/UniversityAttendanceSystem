/// Academic Course Attendance Summary Model
class CourseAttendanceSummary {
  final String courseId;
  final String courseCode;
  final String courseTitle;
  final String sectionNumber;
  final String sectionType; // PRACTICAL | THEORETICAL
  final String teacherName;
  final int totalLectures;
  final int attendedLectures;
  final int absentLectures;
  final int excusedLectures;

  const CourseAttendanceSummary({
    required this.courseId,
    required this.courseCode,
    required this.courseTitle,
    required this.sectionNumber,
    required this.sectionType,
    required this.teacherName,
    required this.totalLectures,
    required this.attendedLectures,
    required this.absentLectures,
    this.excusedLectures = 0,
  });

  /// Attendance percentage calculation
  double get attendancePercentage {
    if (totalLectures == 0) return 100.0;
    return (attendedLectures / totalLectures) * 100.0;
  }

  /// Absence percentage calculation
  double get absencePercentage {
    if (totalLectures == 0) return 0.0;
    return (absentLectures / totalLectures) * 100.0;
  }

  /// Deprivation warning trigger (Absence >= 15% but < 20%)
  bool get isWarningActive => absencePercentage >= 15.0 && absencePercentage < 20.0;

  /// Final Deprivation status trigger (Absence >= 20% by university bylaws)
  bool get isDeprived => absencePercentage >= 20.0;

  Map<String, dynamic> toJson() {
    return {
      'course_id': courseId,
      'course_code': courseCode,
      'course_title': courseTitle,
      'section_number': sectionNumber,
      'section_type': sectionType,
      'teacher_name': teacherName,
      'total_lectures': totalLectures,
      'attended_lectures': attendedLectures,
      'absent_lectures': absentLectures,
      'excused_lectures': excusedLectures,
    };
  }

  factory CourseAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return CourseAttendanceSummary(
      courseId: json['course_id'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '01',
      sectionType: json['section_type'] as String? ?? 'THEORETICAL',
      teacherName: json['teacher_name'] as String? ?? '',
      totalLectures: json['total_lectures'] as int? ?? 0,
      attendedLectures: json['attended_lectures'] as int? ?? 0,
      absentLectures: json['absent_lectures'] as int? ?? 0,
      excusedLectures: json['excused_lectures'] as int? ?? 0,
    );
  }
}
