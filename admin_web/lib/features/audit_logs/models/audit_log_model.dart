/// Model representing a Security & System Operations Audit Log Event
class AuditLogModel {
  final String id;
  final String action;
  final String performedByUserId;
  final String performedByUserName;
  final String performedByUserEmail;
  final String userRole; // 'ADMIN', 'TEACHER', 'DELEGATE', 'STUDENT', 'SYSTEM'
  final String targetEntity;
  final String severity; // 'INFO', 'WARNING', 'CRITICAL'
  final String details;
  final Map<String, dynamic>? metadata;
  final String ipAddress;
  final String? userAgent;
  final DateTime timestamp;

  const AuditLogModel({
    required this.id,
    required this.action,
    required this.performedByUserId,
    required this.performedByUserName,
    required this.performedByUserEmail,
    required this.userRole,
    required this.targetEntity,
    this.severity = 'INFO',
    required this.details,
    this.metadata,
    required this.ipAddress,
    this.userAgent,
    required this.timestamp,
  });

  bool get isCritical => severity.toUpperCase() == 'CRITICAL';
  bool get isWarning => severity.toUpperCase() == 'WARNING';
  bool get isInfo => severity.toUpperCase() == 'INFO';

  String get severityArabic {
    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        return 'حرج (أمني)';
      case 'WARNING':
        return 'تحذير';
      case 'INFO':
      default:
        return 'معلوماتي (عادي)';
    }
  }

  String get actionArabic {
    switch (action.toUpperCase()) {
      case 'ADMIN_LOGIN':
        return 'تسجيل دخول إداري';
      case 'GENERATE_ACTIVATION_CODES':
        return 'توليد رموز التفعيل';
      case 'MANUAL_ATTENDANCE_OVERRIDE':
        return 'تعديل تحضير يدوي';
      case 'MANUAL_ATTENDANCE_APPROVAL':
        return 'اعتماد استثناء حضور';
      case 'MANUAL_ATTENDANCE_REJECT':
        return 'رفض استثناء حضور';
      case 'DEVICE_SECURITY_RESET':
        return 'إعادة ضبط أمان جهاز طالب';
      case 'STUDENTS_BATCH_IMPORT':
        return 'استيراد جماعي للطلاب';
      case 'TEACHER_ASSIGNMENT_CREATED':
        return 'تعيين أستاذ لشعبة';
      case 'DELEGATE_PROMOTED':
        return 'ترقية مندوب وتفويض بث';
      case 'SESSION_FORCE_CLOSED':
        return 'إنهاء قسري لجلسة تحضير';
      default:
        return action;
    }
  }

  String get userRoleArabic {
    switch (userRole.toUpperCase()) {
      case 'ADMIN':
        return 'مسؤول نظام (عمادة)';
      case 'TEACHER':
        return 'عضو هيئة تدريس';
      case 'DELEGATE':
        return 'مندوب معتمد';
      case 'STUDENT':
        return 'طالب';
      case 'SYSTEM':
      default:
        return 'النظام الآلي';
    }
  }

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id']?.toString() ?? '',
      action: json['action']?.toString() ?? 'SYSTEM_EVENT',
      performedByUserId: json['performed_by_user_id']?.toString() ?? '',
      performedByUserName: json['performed_by_user_name']?.toString() ?? 'المسؤول',
      performedByUserEmail: json['performed_by_user_email']?.toString() ?? 'admin@university.edu',
      userRole: json['user_role']?.toString().toUpperCase() ?? 'ADMIN',
      targetEntity: json['target_entity']?.toString() ?? '',
      severity: json['severity']?.toString().toUpperCase() ?? 'INFO',
      details: json['details']?.toString() ?? '',
      metadata: json['metadata'] is Map<String, dynamic> ? json['metadata'] as Map<String, dynamic> : null,
      ipAddress: json['ip_address']?.toString() ?? '127.0.0.1',
      userAgent: json['user_agent']?.toString(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'performed_by_user_id': performedByUserId,
      'performed_by_user_name': performedByUserName,
      'performed_by_user_email': performedByUserEmail,
      'user_role': userRole,
      'target_entity': targetEntity,
      'severity': severity,
      'details': details,
      'metadata': metadata,
      'ip_address': ipAddress,
      'user_agent': userAgent,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  AuditLogModel copyWith({
    String? id,
    String? action,
    String? performedByUserId,
    String? performedByUserName,
    String? performedByUserEmail,
    String? userRole,
    String? targetEntity,
    String? severity,
    String? details,
    Map<String, dynamic>? metadata,
    String? ipAddress,
    String? userAgent,
    DateTime? timestamp,
  }) {
    return AuditLogModel(
      id: id ?? this.id,
      action: action ?? this.action,
      performedByUserId: performedByUserId ?? this.performedByUserId,
      performedByUserName: performedByUserName ?? this.performedByUserName,
      performedByUserEmail: performedByUserEmail ?? this.performedByUserEmail,
      userRole: userRole ?? this.userRole,
      targetEntity: targetEntity ?? this.targetEntity,
      severity: severity ?? this.severity,
      details: details ?? this.details,
      metadata: metadata ?? this.metadata,
      ipAddress: ipAddress ?? this.ipAddress,
      userAgent: userAgent ?? this.userAgent,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
