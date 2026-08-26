/// Model representing a Live/Archived Attendance Session Monitor Item
class SessionMonitorModel {
  final String sessionId;
  final String sessionCode;
  final String courseId;
  final String courseCode;
  final String courseName;
  final String sectionId;
  final String sectionName;
  final String hostType; // 'DELEGATE', 'TEACHER', 'ADMIN'
  final String hostName;
  final String hostNumber;
  final String hallName;
  final int totalEnrolled;
  final int presentCount;
  final int absentCount;
  final String status; // 'ACTIVE', 'LOCKED', 'CLOSED'
  final bool isSynced;
  final String? syncBatchId;
  final DateTime startTime;
  final DateTime? endTime;
  final int bleNonceRotationsCount;
  final int securityAnomaliesCount;

  const SessionMonitorModel({
    required this.sessionId,
    required this.sessionCode,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.sectionId,
    required this.sectionName,
    this.hostType = 'DELEGATE',
    required this.hostName,
    this.hostNumber = '',
    this.hallName = 'قاعة المحاضرات',
    required this.totalEnrolled,
    required this.presentCount,
    required this.absentCount,
    this.status = 'ACTIVE',
    this.isSynced = true,
    this.syncBatchId,
    required this.startTime,
    this.endTime,
    this.bleNonceRotationsCount = 0,
    this.securityAnomaliesCount = 0,
  });

  double get attendanceRate =>
      totalEnrolled > 0 ? (presentCount / totalEnrolled) * 100 : 0.0;

  bool get isActive => status == 'ACTIVE';
  bool get isLocked => status == 'LOCKED';
  bool get isClosed => status == 'CLOSED';

  String get statusArabic {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'جارية الآن';
      case 'LOCKED':
        return 'مغلقة للمسح';
      case 'CLOSED':
        return 'منتهية ومكتملة';
      default:
        return status;
    }
  }

  String get hostTypeArabic {
    switch (hostType.toUpperCase()) {
      case 'DELEGATE':
        return 'مندوب شعبة';
      case 'TEACHER':
        return 'أستاذ المادة';
      case 'ADMIN':
        return 'إدارة النظام';
      default:
        return hostType;
    }
  }

  factory SessionMonitorModel.fromJson(Map<String, dynamic> json) {
    final enrolled = json['total_enrolled'] as int? ??
        int.tryParse(json['total_enrolled']?.toString() ?? '0') ?? 0;
    final present = json['present_count'] as int? ??
        int.tryParse(json['present_count']?.toString() ?? '0') ?? 0;
    final absent = enrolled >= present ? enrolled - present : 0;

    return SessionMonitorModel(
      sessionId: json['session_id']?.toString() ?? json['id']?.toString() ?? '',
      sessionCode: json['session_code']?.toString() ?? 'SESS-LIVE',
      courseId: json['course_id']?.toString() ?? '',
      courseCode: json['course_code']?.toString() ?? 'CS401',
      courseName: json['course_name']?.toString() ?? '',
      sectionId: json['section_id']?.toString() ?? '',
      sectionName: json['section_name']?.toString() ?? 'شعبة 01',
      hostType: json['host_type']?.toString().toUpperCase() ?? 'DELEGATE',
      hostName: json['host_name']?.toString() ?? '',
      hostNumber: json['host_number']?.toString() ?? '',
      hallName: json['hall_name']?.toString() ?? 'مدرج الكلية',
      totalEnrolled: enrolled,
      presentCount: present,
      absentCount: absent,
      status: json['status']?.toString().toUpperCase() ?? 'ACTIVE',
      isSynced: json['is_synced'] as bool? ?? true,
      syncBatchId: json['sync_batch_id']?.toString(),
      startTime: json['start_time'] != null
          ? DateTime.tryParse(json['start_time'].toString()) ?? DateTime.now()
          : DateTime.now(),
      endTime: json['end_time'] != null
          ? DateTime.tryParse(json['end_time'].toString())
          : null,
      bleNonceRotationsCount: json['ble_nonce_rotations_count'] as int? ?? 0,
      securityAnomaliesCount: json['security_anomalies_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'session_code': sessionCode,
      'course_id': courseId,
      'course_code': courseCode,
      'course_name': courseName,
      'section_id': sectionId,
      'section_name': sectionName,
      'host_type': hostType,
      'host_name': hostName,
      'host_number': hostNumber,
      'hall_name': hallName,
      'total_enrolled': totalEnrolled,
      'present_count': presentCount,
      'absent_count': absentCount,
      'status': status,
      'is_synced': isSynced,
      'sync_batch_id': syncBatchId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'ble_nonce_rotations_count': bleNonceRotationsCount,
      'security_anomalies_count': securityAnomaliesCount,
    };
  }

  SessionMonitorModel copyWith({
    String? sessionId,
    String? sessionCode,
    String? courseId,
    String? courseCode,
    String? courseName,
    String? sectionId,
    String? sectionName,
    String? hostType,
    String? hostName,
    String? hostNumber,
    String? hallName,
    int? totalEnrolled,
    int? presentCount,
    int? absentCount,
    String? status,
    bool? isSynced,
    String? syncBatchId,
    DateTime? startTime,
    DateTime? endTime,
    int? bleNonceRotationsCount,
    int? securityAnomaliesCount,
  }) {
    return SessionMonitorModel(
      sessionId: sessionId ?? this.sessionId,
      sessionCode: sessionCode ?? this.sessionCode,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      hostType: hostType ?? this.hostType,
      hostName: hostName ?? this.hostName,
      hostNumber: hostNumber ?? this.hostNumber,
      hallName: hallName ?? this.hallName,
      totalEnrolled: totalEnrolled ?? this.totalEnrolled,
      presentCount: presentCount ?? this.presentCount,
      absentCount: absentCount ?? this.absentCount,
      status: status ?? this.status,
      isSynced: isSynced ?? this.isSynced,
      syncBatchId: syncBatchId ?? this.syncBatchId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      bleNonceRotationsCount: bleNonceRotationsCount ?? this.bleNonceRotationsCount,
      securityAnomaliesCount: securityAnomaliesCount ?? this.securityAnomaliesCount,
    );
  }
}
