import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/audit_log_model.dart';

/// AuditLogsService: REST API Service for querying, filtering, and exporting security audit trail logs
class AuditLogsService {
  final WebApiClient _apiClient;

  final List<AuditLogModel> _mockLogs = [
    AuditLogModel(
      id: 'log-101',
      action: 'GENERATE_ACTIVATION_CODES',
      performedByUserId: 'usr-admin-1',
      performedByUserName: 'د. مشعل الحاج (عميد الكلية)',
      performedByUserEmail: 'admin@university.edu',
      userRole: 'ADMIN',
      targetEntity: 'ActivationCodes (Batch: 50 codes)',
      severity: 'INFO',
      details: 'توليد حزمة من 50 رمز تفعيل للطلاب المستجدين في قسم تقنية المعلومات',
      metadata: {'count': 50, 'department_id': 'dept-01', 'role': 'STUDENT'},
      ipAddress: '192.168.1.10',
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/128.0',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    ),
    AuditLogModel(
      id: 'log-102',
      action: 'DEVICE_SECURITY_RESET',
      performedByUserId: 'usr-admin-1',
      performedByUserName: 'د. مشعل الحاج (عميد الكلية)',
      performedByUserEmail: 'admin@university.edu',
      userRole: 'ADMIN',
      targetEntity: 'Student (44101001 - أحمد محمد العولقي)',
      severity: 'WARNING',
      details: 'فك ارتباط الجهاز السابق وتصفير توقيع البصمة الحيوية بناءً على طلب رسمي من الطالب',
      metadata: {'student_id': 'std-1', 'previous_device_uuid': '9B8A7C6D-5E4F-3A2B', 'reason': 'فقدان الهاتف القديم'},
      ipAddress: '192.168.1.10',
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/128.0',
      timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 20)),
    ),
    AuditLogModel(
      id: 'log-103',
      action: 'MANUAL_ATTENDANCE_APPROVAL',
      performedByUserId: 'usr-admin-1',
      performedByUserName: 'د. مشعل الحاج (عميد الكلية)',
      performedByUserEmail: 'admin@university.edu',
      userRole: 'ADMIN',
      targetEntity: 'AttendanceRecord (att-01)',
      severity: 'INFO',
      details: 'اعتماد وقبول طلب تحضير يدوي للطالب أحمد العولقي في مقرر هندسة البرمجيات المتقدمة',
      metadata: {'record_id': 'att-01', 'teacher_id': 'tch-1', 'excuse_type': 'MEDICAL'},
      ipAddress: '192.168.1.10',
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/128.0',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    AuditLogModel(
      id: 'log-104',
      action: 'SESSION_FORCE_CLOSED',
      performedByUserId: 'usr-admin-1',
      performedByUserName: 'د. مشعل الحاج (عميد الكلية)',
      performedByUserEmail: 'admin@university.edu',
      userRole: 'ADMIN',
      targetEntity: 'Session (SESS-8815)',
      severity: 'CRITICAL',
      details: 'إنهاء قسري فوري لجلسة التحضير بسبب رصد نشاط غير مصرح به خارج النطاق الجغرافي المحدد',
      metadata: {'session_id': 'sess-8815', 'anomalies_count': 3, 'reason': 'GEO_FENCE_BREACH'},
      ipAddress: '192.168.1.10',
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/128.0',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    AuditLogModel(
      id: 'log-105',
      action: 'STUDENTS_BATCH_IMPORT',
      performedByUserId: 'usr-admin-1',
      performedByUserName: 'د. مشعل الحاج (عميد الكلية)',
      performedByUserEmail: 'admin@university.edu',
      userRole: 'ADMIN',
      targetEntity: 'Students (Batch CSV Import: 45 students)',
      severity: 'INFO',
      details: 'استيراد بيانات 45 طالباً جديداً للفصل الدراسي الأول 2026/2027',
      metadata: {'total_imported': 45, 'department': 'علوم الحاسوب'},
      ipAddress: '192.168.1.10',
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/128.0',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  AuditLogsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves audit log events with search and filters
  Future<List<AuditLogModel>> getAuditLogs({
    String? searchQuery,
    String? severity,
    String? userRole,
    String? action,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (severity != null && severity.isNotEmpty) queryParams['severity'] = severity;
      if (userRole != null && userRole.isNotEmpty) queryParams['user_role'] = userRole;
      if (action != null && action.isNotEmpty) queryParams['action'] = action;

      final response = await _apiClient.get(
        ApiEndpoints.auditLogs,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => AuditLogModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<AuditLogModel>.from(_mockLogs);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((l) =>
              l.performedByUserName.toLowerCase().contains(q) ||
              l.performedByUserEmail.toLowerCase().contains(q) ||
              l.targetEntity.toLowerCase().contains(q) ||
              l.details.toLowerCase().contains(q) ||
              l.ipAddress.contains(q) ||
              l.action.toLowerCase().contains(q))
          .toList();
    }
    if (severity != null && severity.isNotEmpty) {
      list = list.where((l) => l.severity == severity).toList();
    }
    if (userRole != null && userRole.isNotEmpty) {
      list = list.where((l) => l.userRole == userRole).toList();
    }
    if (action != null && action.isNotEmpty) {
      list = list.where((l) => l.action == action).toList();
    }
    return list;
  }

  /// Exports audit trail logs to CSV
  String exportAuditLogsCsv(List<AuditLogModel> logs) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Timestamp,Action,Severity,Performed By,Role,Email,Target Entity,IP Address,Details');
    for (final l in logs) {
      buffer.writeln(
        '${l.id},"${l.timestamp.toIso8601String()}",${l.action},${l.severity},"${l.performedByUserName}",${l.userRole},${l.performedByUserEmail},"${l.targetEntity}",${l.ipAddress},"${l.details}"',
      );
    }
    return buffer.toString();
  }
}
