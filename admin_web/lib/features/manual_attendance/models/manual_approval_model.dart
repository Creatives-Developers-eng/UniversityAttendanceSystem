/// Model representing a Teacher-submitted Manual Attendance Exception / Approval Request
class ManualApprovalModel {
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
  final String submittedByTeacherId;
  final String submittedByTeacherName;
  final String submittedByTeacherTitle;
  final String reason;
  final String? attachmentUrl;
  final String status; // 'PENDING', 'APPROVED', 'REJECTED'
  final String? reviewNotes;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime submittedAt;

  const ManualApprovalModel({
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
    required this.submittedByTeacherId,
    required this.submittedByTeacherName,
    this.submittedByTeacherTitle = 'أستاذ المادة',
    required this.reason,
    this.attachmentUrl,
    this.status = 'PENDING',
    this.reviewNotes,
    this.reviewedBy,
    this.reviewedAt,
    required this.submittedAt,
  });

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';

  String get statusArabic {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return 'قيد المراجعة';
      case 'APPROVED':
        return 'معتمد ومقبول';
      case 'REJECTED':
        return 'مرفوض';
      default:
        return status;
    }
  }

  factory ManualApprovalModel.fromJson(Map<String, dynamic> json) {
    return ManualApprovalModel(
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
      submittedByTeacherId: json['submitted_by_teacher_id']?.toString() ?? '',
      submittedByTeacherName: json['submitted_by_teacher_name']?.toString() ?? 'أستاذ المادة',
      submittedByTeacherTitle: json['submitted_by_teacher_title']?.toString() ?? 'أستاذ المقرر',
      reason: json['reason']?.toString() ?? '',
      attachmentUrl: json['attachment_url']?.toString(),
      status: json['status']?.toString().toUpperCase() ?? 'PENDING',
      reviewNotes: json['review_notes']?.toString(),
      reviewedBy: json['reviewed_by']?.toString(),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'].toString())
          : null,
      submittedAt: json['submitted_at'] != null
          ? DateTime.tryParse(json['submitted_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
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
      'submitted_by_teacher_id': submittedByTeacherId,
      'submitted_by_teacher_name': submittedByTeacherName,
      'submitted_by_teacher_title': submittedByTeacherTitle,
      'reason': reason,
      'attachment_url': attachmentUrl,
      'status': status,
      'review_notes': reviewNotes,
      'reviewed_by': reviewedBy,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'submitted_at': submittedAt.toIso8601String(),
    };
  }

  ManualApprovalModel copyWith({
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
    String? submittedByTeacherId,
    String? submittedByTeacherName,
    String? submittedByTeacherTitle,
    String? reason,
    String? attachmentUrl,
    String? status,
    String? reviewNotes,
    String? reviewedBy,
    DateTime? reviewedAt,
    DateTime? submittedAt,
  }) {
    return ManualApprovalModel(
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
      submittedByTeacherId: submittedByTeacherId ?? this.submittedByTeacherId,
      submittedByTeacherName: submittedByTeacherName ?? this.submittedByTeacherName,
      submittedByTeacherTitle: submittedByTeacherTitle ?? this.submittedByTeacherTitle,
      reason: reason ?? this.reason,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      status: status ?? this.status,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }
}
