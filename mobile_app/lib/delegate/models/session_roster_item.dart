/// Student Roster Item in an Attendance Session
class SessionRosterItem {
  final String studentId;
  final String studentNumber;
  final String fullName;
  final String attendanceState; // Present | Absent | Late | Excused
  final String? attendanceMethod; // QR | Biometric | Manual
  final DateTime? checkInTime;
  final bool isManualOverride;

  const SessionRosterItem({
    required this.studentId,
    required this.studentNumber,
    required this.fullName,
    this.attendanceState = 'Absent',
    this.attendanceMethod,
    this.checkInTime,
    this.isManualOverride = false,
  });

  bool get isPresent => attendanceState.toLowerCase() == 'present';
  bool get isAbsent => attendanceState.toLowerCase() == 'absent';
  bool get isLate => attendanceState.toLowerCase() == 'late';
  bool get isExcused => attendanceState.toLowerCase() == 'excused';

  SessionRosterItem copyWith({
    String? attendanceState,
    String? attendanceMethod,
    DateTime? checkInTime,
    bool? isManualOverride,
  }) {
    return SessionRosterItem(
      studentId: studentId,
      studentNumber: studentNumber,
      fullName: fullName,
      attendanceState: attendanceState ?? this.attendanceState,
      attendanceMethod: attendanceMethod ?? this.attendanceMethod,
      checkInTime: checkInTime ?? this.checkInTime,
      isManualOverride: isManualOverride ?? this.isManualOverride,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_number': studentNumber,
      'full_name': fullName,
      'attendance_state': attendanceState,
      'attendance_method': attendanceMethod,
      'check_in_time': checkInTime?.toIso8601String(),
      'is_manual_override': isManualOverride,
    };
  }

  factory SessionRosterItem.fromJson(Map<String, dynamic> json) {
    return SessionRosterItem(
      studentId: json['student_id'] as String? ?? '',
      studentNumber: json['student_number'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      attendanceState: json['attendance_state'] as String? ?? 'Absent',
      attendanceMethod: json['attendance_method'] as String?,
      checkInTime: json['check_in_time'] != null
          ? DateTime.parse(json['check_in_time'] as String)
          : null,
      isManualOverride: json['is_manual_override'] as bool? ?? false,
    );
  }
}
