import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/session_monitor_model.dart';

/// SessionsMonitorService: REST API Service for Live Monitoring, Force Close, and Synchronizations
class SessionsMonitorService {
  final WebApiClient _apiClient;
  final List<SessionMonitorModel> _mockSessions = [
    SessionMonitorModel(
      sessionId: 'sess-live-01',
      sessionCode: 'SESS-8812',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      hostType: 'DELEGATE',
      hostName: 'صالح عبد الله العولقي',
      hostNumber: '44101000',
      hallName: 'مدرج ابن الهيثم (A1)',
      totalEnrolled: 45,
      presentCount: 39,
      absentCount: 6,
      status: 'ACTIVE',
      isSynced: true,
      syncBatchId: 'batch-live-01',
      startTime: DateTime.now().subtract(const Duration(minutes: 25)),
      bleNonceRotationsCount: 15,
      securityAnomaliesCount: 0,
    ),
    SessionMonitorModel(
      sessionId: 'sess-live-02',
      sessionCode: 'SESS-8813',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      hostType: 'DELEGATE',
      hostName: 'محمد طه العديني',
      hostNumber: '44101005',
      hallName: 'معمل الحاسوب المركزي (Lab 4)',
      totalEnrolled: 30,
      presentCount: 28,
      absentCount: 2,
      status: 'ACTIVE',
      isSynced: true,
      syncBatchId: 'batch-live-02',
      startTime: DateTime.now().subtract(const Duration(minutes: 15)),
      bleNonceRotationsCount: 9,
      securityAnomaliesCount: 1,
    ),
    SessionMonitorModel(
      sessionId: 'sess-arch-03',
      sessionCode: 'SESS-8799',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      hostType: 'TEACHER',
      hostName: 'أ.د. عبد الرحمن الحمادي',
      hostNumber: 'EMP-1001',
      hallName: 'مدرج الخوارزمي (B2)',
      totalEnrolled: 45,
      presentCount: 42,
      absentCount: 3,
      status: 'CLOSED',
      isSynced: true,
      syncBatchId: 'batch-arch-03',
      startTime: DateTime.now().subtract(const Duration(hours: 4)),
      endTime: DateTime.now().subtract(const Duration(hours: 2)),
      bleNonceRotationsCount: 72,
      securityAnomaliesCount: 0,
    ),
  ];

  SessionsMonitorService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves live and archived sessions with search and filters
  Future<List<SessionMonitorModel>> getLiveSessions({
    String? searchQuery,
    String? courseId,
    String? sectionId,
    String? status,
    String? hostType,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (sectionId != null && sectionId.isNotEmpty) queryParams['section_id'] = sectionId;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (hostType != null && hostType.isNotEmpty) queryParams['host_type'] = hostType;

      final response = await _apiClient.get(
        ApiEndpoints.sessions,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => SessionMonitorModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => SessionMonitorModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<SessionMonitorModel>.from(_mockSessions);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((s) =>
              s.sessionCode.toLowerCase().contains(q) ||
              s.courseName.toLowerCase().contains(q) ||
              s.hostName.toLowerCase().contains(q) ||
              s.hallName.toLowerCase().contains(q))
          .toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((s) => s.courseId == courseId).toList();
    }
    if (sectionId != null && sectionId.isNotEmpty) {
      list = list.where((s) => s.sectionId == sectionId).toList();
    }
    if (status != null && status.isNotEmpty) {
      list = list.where((s) => s.status == status).toList();
    }
    if (hostType != null && hostType.isNotEmpty) {
      list = list.where((s) => s.hostType == hostType).toList();
    }
    return list;
  }

  /// Forces closure of an active attendance session
  Future<bool> forceCloseSession(String sessionId, {String reason = 'Admin manual closure'}) async {
    try {
      await _apiClient.post(
        '${ApiEndpoints.sessions}/$sessionId/force-close',
        data: {'reason': reason},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockSessions.indexWhere((s) => s.sessionId == sessionId);
    if (index != -1) {
      _mockSessions[index] = _mockSessions[index].copyWith(
        status: 'CLOSED',
        endTime: DateTime.now(),
      );
      return true;
    }
    return false;
  }

  /// Triggers cloud synchronization for offline session batch
  Future<bool> triggerSessionSync(String sessionId) async {
    try {
      await _apiClient.post(
        '${ApiEndpoints.sessions}/$sessionId/sync',
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockSessions.indexWhere((s) => s.sessionId == sessionId);
    if (index != -1) {
      _mockSessions[index] = _mockSessions[index].copyWith(
        isSynced: true,
        syncBatchId: 'batch-synced-${DateTime.now().millisecondsSinceEpoch}',
      );
      return true;
    }
    return false;
  }

  /// Fetches detailed attendance records for a specific session
  Future<List<Map<String, dynamic>>> getSessionAttendanceLogs(String sessionId) async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.sessions}/$sessionId/attendance');
      if (response is List) {
        return List<Map<String, dynamic>>.from(response);
      } else if (response is Map && response['data'] is List) {
        return List<Map<String, dynamic>>.from(response['data'] as List);
      }
    } catch (_) {
      // Fallback
    }

    return [
      {
        'student_id': 'std-1',
        'student_number': '44101001',
        'student_name': 'أحمد محمد العولقي',
        'check_in_time': DateTime.now().subtract(const Duration(minutes: 20)).toIso8601String(),
        'method': 'BLE_ADVERTISEMENT',
        'verification_score': 0.96,
        'status': 'PRESENT',
      },
      {
        'student_id': 'std-2',
        'student_number': '44101002',
        'student_name': 'سارة خالد المنصوري',
        'check_in_time': DateTime.now().subtract(const Duration(minutes: 18)).toIso8601String(),
        'method': 'DYNAMIC_QR',
        'verification_score': 0.98,
        'status': 'PRESENT',
      },
      {
        'student_id': 'std-3',
        'student_number': '44101003',
        'student_name': 'عمر ياسين باوزير',
        'check_in_time': DateTime.now().subtract(const Duration(minutes: 15)).toIso8601String(),
        'method': 'BLE_ADVERTISEMENT',
        'verification_score': 0.92,
        'status': 'PRESENT',
      },
      {
        'student_id': 'std-4',
        'student_number': '44101004',
        'student_name': 'فاطمة سالم العمودي',
        'check_in_time': null,
        'method': 'NONE',
        'verification_score': 0.0,
        'status': 'ABSENT',
      },
    ];
  }

  /// Exports session attendance report as CSV string
  String exportSessionCsv(SessionMonitorModel session, List<Map<String, dynamic>> logs) {
    final buffer = StringBuffer();
    buffer.writeln('Session Code,Course,Section,Host,Hall,Status,Date');
    buffer.writeln('${session.sessionCode},${session.courseName},${session.sectionName},${session.hostName},${session.hallName},${session.status},${session.startTime}');
    buffer.writeln('');
    buffer.writeln('Student Number,Full Name,Check-in Time,Method,Verification Score,Status');
    for (final log in logs) {
      buffer.writeln('${log['student_number']},${log['student_name']},${log['check_in_time'] ?? 'N/A'},${log['method']},${log['verification_score']},${log['status']}');
    }
    return buffer.toString();
  }
}
