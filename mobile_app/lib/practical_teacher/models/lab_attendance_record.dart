/// Student Practical Experiment Attendance and Evaluation Model
class LabAttendanceRecord {
  final String recordId;
  final String studentId;
  final String studentNumber;
  final String studentName;
  final String experimentName;
  final String attendanceState; // Present | Absent | Late | Excused
  final double? experimentScore; // e.g. 0 to 10 marks
  final String? notes;
  final bool isExcusedApproved;

  const LabAttendanceRecord({
    required this.recordId,
    required this.studentId,
    required this.studentNumber,
    required this.studentName,
    required this.experimentName,
    this.attendanceState = 'Absent',
    this.experimentScore,
    this.notes,
    this.isExcusedApproved = false,
  });

  bool get isPresent => attendanceState.toLowerCase() == 'present';
  bool get isAbsent => attendanceState.toLowerCase() == 'absent';
  bool get isExcused => attendanceState.toLowerCase() == 'excused';

  LabAttendanceRecord copyWith({
    String? attendanceState,
    double? experimentScore,
    String? notes,
    bool? isExcusedApproved,
  }) {
    return LabAttendanceRecord(
      recordId: recordId,
      studentId: studentId,
      studentNumber: studentNumber,
      studentName: studentName,
      experimentName: experimentName,
      attendanceState: attendanceState ?? this.attendanceState,
      experimentScore: experimentScore ?? this.experimentScore,
      notes: notes ?? this.notes,
      isExcusedApproved: isExcusedApproved ?? this.isExcusedApproved,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'record_id': recordId,
      'student_id': studentId,
      'student_number': studentNumber,
      'student_name': studentName,
      'experiment_name': experimentName,
      'attendance_state': attendanceState,
      'experiment_score': experimentScore,
      'notes': notes,
      'is_excused_approved': isExcusedApproved,
    };
  }

  factory LabAttendanceRecord.fromJson(Map<String, dynamic> json) {
    return LabAttendanceRecord(
      recordId: json['record_id'] as String? ?? '',
      studentId: json['student_id'] as String? ?? '',
      studentNumber: json['student_number'] as String? ?? '',
      studentName: json['student_name'] as String? ?? '',
      experimentName: json['experiment_name'] as String? ?? '',
      attendanceState: json['attendance_state'] as String? ?? 'Absent',
      experimentScore: (json['experiment_score'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      isExcusedApproved: json['is_excused_approved'] as bool? ?? false,
    );
  }
}
