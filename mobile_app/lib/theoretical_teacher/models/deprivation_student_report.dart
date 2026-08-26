/// Student Academic Deprivation Status Classification
enum DeprivationLevel {
  safe,
  warning,
  deprived,
}

/// Student Deprivation and Attendance Breakdown Report Model
class DeprivationStudentReport {
  final String studentId;
  final String studentNumber;
  final String studentName;
  final int totalLectures;
  final int attendedCount;
  final int absentCount;
  final int excusedCount;

  const DeprivationStudentReport({
    required this.studentId,
    required this.studentNumber,
    required this.studentName,
    required this.totalLectures,
    required this.attendedCount,
    required this.absentCount,
    this.excusedCount = 0,
  });

  /// Absence percentage calculation
  double get absencePercentage {
    if (totalLectures == 0) return 0.0;
    return (absentCount / totalLectures) * 100.0;
  }

  /// Attendance percentage calculation
  double get attendancePercentage {
    if (totalLectures == 0) return 100.0;
    return (attendedCount / totalLectures) * 100.0;
  }

  /// Deprivation level according to bylaws (15% Warning, 20% Deprived)
  DeprivationLevel get level {
    if (absencePercentage >= 20.0) return DeprivationLevel.deprived;
    if (absencePercentage >= 15.0) return DeprivationLevel.warning;
    return DeprivationLevel.safe;
  }

  bool get isDeprived => level == DeprivationLevel.deprived;
  bool get isWarning => level == DeprivationLevel.warning;
  bool get isSafe => level == DeprivationLevel.safe;

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_number': studentNumber,
      'student_name': studentName,
      'total_lectures': totalLectures,
      'attended_count': attendedCount,
      'absent_count': absentCount,
      'excused_count': excusedCount,
      'absence_percentage': absencePercentage,
      'deprivation_level': level.name,
    };
  }

  factory DeprivationStudentReport.fromJson(Map<String, dynamic> json) {
    return DeprivationStudentReport(
      studentId: json['student_id'] as String? ?? '',
      studentNumber: json['student_number'] as String? ?? '',
      studentName: json['student_name'] as String? ?? '',
      totalLectures: json['total_lectures'] as int? ?? 0,
      attendedCount: json['attended_count'] as int? ?? 0,
      absentCount: json['absent_count'] as int? ?? 0,
      excusedCount: json['excused_count'] as int? ?? 0,
    );
  }
}
