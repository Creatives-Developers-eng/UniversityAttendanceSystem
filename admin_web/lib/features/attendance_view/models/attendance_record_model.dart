/// Model representing an individual Student Attendance Record
class AttendanceRecordModel {
  final String id;
  final String studentId;
  final String studentNumber;
  final String studentName;
  final String sessionId;
  final String sessionCode;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String sectionId;
  final String sectionName;
  final String status; // 'PRESENT', 'ABSENT', 'LATE', 'EXCUSED'
  final String verificationMethod; // 'BLE', 'QR', 'MANUAL', 'BIOMETRIC'
  final double verificationScore;
  final DateTime? checkInTime;
  final DateTime date;
  final String? verifiedBy;
  final String? excuseReason;
  final bool isSynced;

  const AttendanceRecordModel({
    required this.id,
    required this.studentId,
    required this.studentNumber,
    required this.studentName,
    required this.sessionId,
    required this.sessionCode,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.sectionId,
    required this.sectionName,
    this.status = 'PRESENT',
    this.verificationMethod = 'BLE',
    this.verificationScore = 1.0,
    this.checkInTime,
    required this.date,
    this.verifiedBy,
    this.excuseReason,
    this.isSynced = true,
  });

  bool get isPresent => status == 'PRESENT';
  bool get isAbsent => status == 'ABSENT';
  bool get isLate => status == 'LATE';
  bool get isExcused => status == 'EXCUSED';

  String get statusArabic {
    switch (status.toUpperCase()) {
      case 'PRESENT':
        return 'حاضر';
      case 'ABSENT':
        return 'غائب';
      case 'LATE':
        return 'متأخر';
      case 'EXCUSED':
        return 'معذور';
      default:
        return status;
    }
  }

  String get methodArabic {
    switch (verificationMethod.toUpperCase()) {
      case 'BLE':
        return 'بث البلوتوث (BLE)';
      case 'QR':
        return 'رمز الاستجابة (Dynamic QR)';
      case 'MANUAL':
        return 'تحضير يدوي';
      case 'BIOMETRIC':
        return 'مطابقة حيوية';
      default:
        return verificationMethod;
    }
  }

  String get dateFormatted => date.toIso8601String().substring(0, 10);
  String get timeFormatted => checkInTime != null
      ? '${checkInTime!.hour}:${checkInTime!.minute.toString().padLeft(2, '0')}'
      : 'غائب';
  String get verificationMethodArabic => methodArabic;

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRecordModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? '',
      studentName: json['student_name']?.toString() ?? json['full_name']?.toString() ?? '',
      sessionId: json['session_id']?.toString() ?? '',
      sessionCode: json['session_code']?.toString() ?? 'SESS-101',
      courseId: json['course_id']?.toString() ?? '',
      courseCode: json['course_code']?.toString() ?? 'CS401',
      courseName: json['course_name']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? 'شعبة 01',
      status: json['status']?.toString().toUpperCase() ?? 'PRESENT',
      verificationMethod: json['verification_method']?.toString().toUpperCase() ?? 'BLE',
      verificationScore: (json['verification_score'] as num?)?.toDouble() ?? 1.0,
      checkInTime: json['check_in_time'] != null
          ? DateTime.tryParse(json['check_in_time'].toString())
          : null,
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      verifiedBy: json['verified_by']?.toString(),
      excuseReason: json['excuse_reason']?.toString(),
      isSynced: json['is_synced'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'student_number': studentNumber,
      'student_name': studentName,
      'session_id': sessionId,
      'session_code': sessionCode,
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'section_id': sectionId,
      'section_name': sectionName,
      'status': status,
      'verification_method': verificationMethod,
      'verification_score': verificationScore,
      'check_in_time': checkInTime?.toIso8601String(),
      'date': date.toIso8601String(),
      'verified_by': verifiedBy,
      'excuse_reason': excuseReason,
      'is_synced': isSynced,
    };
  }

  AttendanceRecordModel copyWith({
    String? id,
    String? studentId,
    String? studentNumber,
    String? studentName,
    String? sessionId,
    String? sessionCode,
    String? courseId,
    String? courseCode,
    String? courseName,
    String? sectionId,
    String? sectionName,
    String? status,
    String? verificationMethod,
    double? verificationScore,
    DateTime? checkInTime,
    DateTime? date,
    String? verifiedBy,
    String? excuseReason,
    bool? isSynced,
  }) {
    return AttendanceRecordModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentNumber: studentNumber ?? this.studentNumber,
      studentName: studentName ?? this.studentName,
      sessionId: sessionId ?? this.sessionId,
      sessionCode: sessionCode ?? this.sessionCode,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      status: status ?? this.status,
      verificationMethod: verificationMethod ?? this.verificationMethod,
      verificationScore: verificationScore ?? this.verificationScore,
      checkInTime: checkInTime ?? this.checkInTime,
      date: date ?? this.date,
      verifiedBy: verifiedBy ?? this.verifiedBy,
      excuseReason: excuseReason ?? this.excuseReason,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
