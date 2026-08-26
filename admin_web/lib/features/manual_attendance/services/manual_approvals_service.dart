import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/manual_approval_model.dart';

/// ManualApprovalsService: REST API Service for Reviewing, Approving, and Rejecting Manual Attendance Requests
class ManualApprovalsService {
  final WebApiClient _apiClient;
  final List<ManualApprovalModel> _mockApprovals = [
    ManualApprovalModel(
      id: 'appr-01',
      studentId: 'std-1',
      studentNumber: '44101001',
      studentName: 'أحمد محمد العولقي',
      sessionId: 'sess-8812',
      sessionCode: 'SESS-8812',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      submittedByTeacherId: 'tch-1',
      submittedByTeacherName: 'أ.د. عبد الرحمن الحمادي',
      submittedByTeacherTitle: 'أستاذ دكتور',
      reason: 'عذر طبي رسمي معتمد من المستشفى الجامعي، تم تسليم التقرير للأستاذ',
      status: 'APPROVED',
      reviewNotes: 'تمت مطابقة التقرير الطبي مع الإدارة الطبية بالكلية',
      reviewedBy: 'العمادة - أمانة الشؤون الأكاديمية',
      reviewedAt: DateTime.now().subtract(const Duration(days: 1)),
      submittedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ManualApprovalModel(
      id: 'appr-02',
      studentId: 'std-3',
      studentNumber: '44101003',
      studentName: 'عمر ياسين باوزير',
      sessionId: 'sess-8812',
      sessionCode: 'SESS-8812',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      submittedByTeacherId: 'tch-1',
      submittedByTeacherName: 'أ.د. عبد الرحمن الحمادي',
      submittedByTeacherTitle: 'أستاذ دكتور',
      reason: 'خلل مفاجئ في بلوتوث هاتف الطالب أثناء المحاضرة، وتحقق الأستاذ من تواجده في المقعد الأول',
      status: 'PENDING',
      submittedAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ManualApprovalModel(
      id: 'appr-03',
      studentId: 'std-4',
      studentNumber: '44101004',
      studentName: 'فاطمة سالم العمودي',
      sessionId: 'sess-8813',
      sessionCode: 'SESS-8813',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      submittedByTeacherId: 'tch-3',
      submittedByTeacherName: 'م. مروان القدسي',
      submittedByTeacherTitle: 'معيد / مدرس عملي',
      reason: 'مشاركة الطالبة في مؤتمر البحث العلمي السنوي ممثلة عن الكلية',
      status: 'PENDING',
      submittedAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    ManualApprovalModel(
      id: 'appr-04',
      studentId: 'std-5',
      studentNumber: '44101005',
      studentName: 'محمد طه العديني',
      sessionId: 'sess-8813',
      sessionCode: 'SESS-8813',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      submittedByTeacherId: 'tch-3',
      submittedByTeacherName: 'م. مروان القدسي',
      submittedByTeacherTitle: 'معيد / مدرس عملي',
      reason: 'تأخر عن الجلسة 45 دقيقة بدون عذر مسبق',
      status: 'REJECTED',
      reviewNotes: 'تجاوز الحد المسموح للتأخير ولا ينطبق عليه شرط العذر المقبول',
      reviewedBy: 'العمادة',
      reviewedAt: DateTime.now().subtract(const Duration(days: 3)),
      submittedAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  ManualApprovalsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves manual approval requests with search and filters
  Future<List<ManualApprovalModel>> getApprovals({
    String? searchQuery,
    String? status,
    String? courseId,
    String? teacherId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (teacherId != null && teacherId.isNotEmpty) queryParams['teacher_id'] = teacherId;

      final response = await _apiClient.get(
        ApiEndpoints.manualApprovals,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => ManualApprovalModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => ManualApprovalModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<ManualApprovalModel>.from(_mockApprovals);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((a) =>
              a.studentName.toLowerCase().contains(q) ||
              a.studentNumber.toLowerCase().contains(q) ||
              a.submittedByTeacherName.toLowerCase().contains(q) ||
              a.courseName.toLowerCase().contains(q) ||
              a.reason.toLowerCase().contains(q))
          .toList();
    }
    if (status != null && status.isNotEmpty) {
      list = list.where((a) => a.status == status).toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((a) => a.courseId == courseId).toList();
    }
    if (teacherId != null && teacherId.isNotEmpty) {
      list = list.where((a) => a.submittedByTeacherId == teacherId).toList();
    }
    return list;
  }

  /// Approves a manual attendance request
  Future<ManualApprovalModel> approveRequest(String id, {String? notes}) async {
    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.manualApprovals}/$id/approve',
        data: {'review_notes': notes},
      );
      if (response is Map<String, dynamic>) {
        return ManualApprovalModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockApprovals.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updated = _mockApprovals[index].copyWith(
        status: 'APPROVED',
        reviewNotes: notes ?? 'تم الاعتماد رسمياً من إدارة النظام',
        reviewedBy: 'العمادة / إدارة النظام',
        reviewedAt: DateTime.now(),
      );
      _mockApprovals[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'طلب الاعتماد غير موجود');
  }

  /// Rejects a manual attendance request
  Future<ManualApprovalModel> rejectRequest(String id, {required String reason}) async {
    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.manualApprovals}/$id/reject',
        data: {'rejection_reason': reason},
      );
      if (response is Map<String, dynamic>) {
        return ManualApprovalModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockApprovals.indexWhere((a) => a.id == id);
    if (index != -1) {
      final updated = _mockApprovals[index].copyWith(
        status: 'REJECTED',
        reviewNotes: reason,
        reviewedBy: 'العمادة / إدارة النظام',
        reviewedAt: DateTime.now(),
      );
      _mockApprovals[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'طلب الاعتماد غير موجود');
  }

  /// Exports approval records to CSV
  String exportApprovalsCsv(List<ManualApprovalModel> list) {
    final buffer = StringBuffer();
    buffer.writeln('Student Number,Student Name,Course,Section,Teacher,Reason,Status,Review Notes,Date');
    for (final a in list) {
      buffer.writeln(
          '${a.studentNumber},"${a.studentName}","${a.courseName}",${a.sectionName},"${a.submittedByTeacherName}","${a.reason}",${a.status},"${a.reviewNotes ?? ''}",${a.submittedAt.toIso8601String().substring(0, 10)}');
    }
    return buffer.toString();
  }
}
