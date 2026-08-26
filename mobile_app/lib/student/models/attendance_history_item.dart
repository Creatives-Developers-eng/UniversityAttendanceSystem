/// Individual Lecture Attendance Record Model
class AttendanceHistoryItem {
  final String recordId;
  final String courseTitle;
  final String courseCode;
  final String sectionNumber;
  final String attendanceState; // Present | Absent | Late | Excused
  final String attendanceMethod; // QR | Biometric | Manual
  final DateTime lectureDate;
  final String? note;

  const AttendanceHistoryItem({
    required this.recordId,
    required this.courseTitle,
    required this.courseCode,
    required this.sectionNumber,
    required this.attendanceState,
    required this.attendanceMethod,
    required this.lectureDate,
    this.note,
  });

  bool get isPresent => attendanceState.toLowerCase() == 'present';
  bool get isAbsent => attendanceState.toLowerCase() == 'absent';
  bool get isLate => attendanceState.toLowerCase() == 'late';
  bool get isExcused => attendanceState.toLowerCase() == 'excused';

  Map<String, dynamic> toJson() {
    return {
      'record_id': recordId,
      'course_title': courseTitle,
      'course_code': courseCode,
      'section_number': sectionNumber,
      'attendance_state': attendanceState,
      'attendance_method': attendanceMethod,
      'lecture_date': lectureDate.toIso8601String(),
      'note': note,
    };
  }

  factory AttendanceHistoryItem.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryItem(
      recordId: json['record_id'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '01',
      attendanceState: json['attendance_state'] as String? ?? 'Present',
      attendanceMethod: json['attendance_method'] as String? ?? 'QR',
      lectureDate: json['lecture_date'] != null
          ? DateTime.parse(json['lecture_date'] as String)
          : DateTime.now(),
      note: json['note'] as String?,
    );
  }
}
