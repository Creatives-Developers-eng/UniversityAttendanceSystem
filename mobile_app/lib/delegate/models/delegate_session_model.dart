/// Academic Session State Lifecycle
enum AcademicSessionState {
  created,
  open,
  locked,
  closed,
}

/// Delegate Managed Academic Attendance Session Model
class DelegateSessionModel {
  final String sessionId;
  final String courseId;
  final String courseCode;
  final String courseTitle;
  final String sectionNumber;
  final String sectionType; // PRACTICAL | THEORETICAL
  final String teacherName;
  final String hallName;
  final AcademicSessionState sessionState;
  final int totalStudents;
  final int presentCount;
  final int absentCount;
  final DateTime? startTime;
  final DateTime? endTime;
  final String? qrToken;

  const DelegateSessionModel({
    required this.sessionId,
    required this.courseId,
    required this.courseCode,
    required this.courseTitle,
    required this.sectionNumber,
    required this.sectionType,
    required this.teacherName,
    required this.hallName,
    this.sessionState = AcademicSessionState.created,
    required this.totalStudents,
    this.presentCount = 0,
    this.absentCount = 0,
    this.startTime,
    this.endTime,
    this.qrToken,
  });

  bool get isOpen => sessionState == AcademicSessionState.open;
  bool get isLocked => sessionState == AcademicSessionState.locked;
  bool get isClosed => sessionState == AcademicSessionState.closed;

  double get attendanceRate {
    if (totalStudents == 0) return 0.0;
    return (presentCount / totalStudents) * 100.0;
  }

  DelegateSessionModel copyWith({
    AcademicSessionState? sessionState,
    int? presentCount,
    int? absentCount,
    DateTime? startTime,
    DateTime? endTime,
    String? qrToken,
  }) {
    return DelegateSessionModel(
      sessionId: sessionId,
      courseId: courseId,
      courseCode: courseCode,
      courseTitle: courseTitle,
      sectionNumber: sectionNumber,
      sectionType: sectionType,
      teacherName: teacherName,
      hallName: hallName,
      sessionState: sessionState ?? this.sessionState,
      totalStudents: totalStudents,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      qrToken: qrToken ?? this.qrToken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'course_id': courseId,
      'course_code': courseCode,
      'course_title': courseTitle,
      'section_number': sectionNumber,
      'section_type': sectionType,
      'teacher_name': teacherName,
      'hall_name': hallName,
      'session_state': sessionState.name,
      'total_students': totalStudents,
      'present_count': presentCount,
      'absent_count': absentCount,
      'start_time': startTime?.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'qr_token': qrToken,
    };
  }

  factory DelegateSessionModel.fromJson(Map<String, dynamic> json) {
    AcademicSessionState parseState(String? state) {
      switch (state?.toLowerCase()) {
        case 'open':
          return AcademicSessionState.open;
        case 'locked':
          return AcademicSessionState.locked;
        case 'closed':
          return AcademicSessionState.closed;
        default:
          return AcademicSessionState.created;
      }
    }

    return DelegateSessionModel(
      sessionId: json['session_id'] as String? ?? '',
      courseId: json['course_id'] as String? ?? '',
      courseCode: json['course_code'] as String? ?? '',
      courseTitle: json['course_title'] as String? ?? '',
      sectionNumber: json['section_number'] as String? ?? '01',
      sectionType: json['section_type'] as String? ?? 'THEORETICAL',
      teacherName: json['teacher_name'] as String? ?? '',
      hallName: json['hall_name'] as String? ?? 'قاعة 101',
      sessionState: parseState(json['session_state'] as String?),
      totalStudents: json['total_students'] as int? ?? 0,
      presentCount: json['present_count'] as int? ?? 0,
      absentCount: json['absent_count'] as int? ?? 0,
      startTime: json['start_time'] != null
          ? DateTime.parse(json['start_time'] as String)
          : null,
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      qrToken: json['qr_token'] as String?,
    );
  }
}
