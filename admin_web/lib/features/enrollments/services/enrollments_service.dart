import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/enrollment_model.dart';

/// EnrollmentsService: REST API Service for Student Section Enrollments, Transfers, and Drops
class EnrollmentsService {
  final WebApiClient _apiClient;
  final List<EnrollmentModel> _mockEnrollments = [
    EnrollmentModel(
      id: 'enr-1',
      studentId: 'std-1',
      studentNumber: '44101001',
      studentName: 'أحمد محمد العولقي',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'علوم الحاسوب',
      status: EnrollmentStatus.active,
      enrolledAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    EnrollmentModel(
      id: 'enr-2',
      studentId: 'std-2',
      studentNumber: '44101002',
      studentName: 'سارة خالد المنصوري',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'علوم الحاسوب',
      status: EnrollmentStatus.active,
      enrolledAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    EnrollmentModel(
      id: 'enr-3',
      studentId: 'std-3',
      studentNumber: '44101003',
      studentName: 'عمر ياسين الحكيمي',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي)',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      departmentName: 'علوم الحاسوب',
      status: EnrollmentStatus.active,
      enrolledAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    EnrollmentModel(
      id: 'enr-4',
      studentId: 'std-4',
      studentNumber: '44101004',
      studentName: 'بلال منير القدسي',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'هندسة البرمجيات',
      status: EnrollmentStatus.dropped,
      enrolledAt: DateTime.now().subtract(const Duration(days: 45)),
    ),
  ];

  EnrollmentsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves enrollments with search and filters by section, course, or status
  Future<List<EnrollmentModel>> getEnrollments({
    String? searchQuery,
    String? sectionId,
    String? courseId,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (sectionId != null && sectionId.isNotEmpty) queryParams['section_id'] = sectionId;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final response = await _apiClient.get(
        ApiEndpoints.enrollments,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<EnrollmentModel>.from(_mockEnrollments);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((e) =>
              e.studentName.toLowerCase().contains(q) ||
              e.studentNumber.toLowerCase().contains(q) ||
              e.courseName.toLowerCase().contains(q))
          .toList();
    }
    if (sectionId != null && sectionId.isNotEmpty) {
      list = list.where((e) => e.sectionId == sectionId).toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((e) => e.courseId == courseId).toList();
    }
    if (status != null && status.isNotEmpty) {
      list = list.where((e) => e.status.name.toUpperCase() == status.toUpperCase()).toList();
    }
    return list;
  }

  /// Enrolls a single student in a section
  Future<EnrollmentModel> enrollSingleStudent({
    required String studentId,
    required String studentNumber,
    required String studentName,
    required String sectionId,
    required String sectionName,
    required String courseId,
    required String courseCode,
    required String courseName,
    String departmentName = 'علوم الحاسوب',
  }) async {
    final payload = {
      'student_id': studentId,
      'section_id': sectionId,
    };

    try {
      final response = await _apiClient.post(
        ApiEndpoints.enrollments,
        data: payload,
      );
      if (response is Map<String, dynamic>) {
        final enr = EnrollmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockEnrollments.add(enr);
        return enr;
      }
    } catch (_) {
      // Fallback
    }

    final newEnr = EnrollmentModel(
      id: 'enr-${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      studentNumber: studentNumber,
      studentName: studentName,
      sectionId: sectionId,
      sectionName: sectionName,
      courseId: courseId,
      courseCode: courseCode,
      courseName: courseName,
      departmentName: departmentName,
      status: EnrollmentStatus.active,
      enrolledAt: DateTime.now(),
    );
    _mockEnrollments.add(newEnr);
    return newEnr;
  }

  /// Batch enrolls multiple students in a section
  Future<List<EnrollmentModel>> enrollBatchStudents({
    required List<Map<String, String>> students,
    required String sectionId,
    required String sectionName,
    required String courseId,
    required String courseCode,
    required String courseName,
  }) async {
    final payload = {
      'student_ids': students.map((s) => s['id']).toList(),
      'section_id': sectionId,
    };

    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.enrollments}/batch',
        data: payload,
      );
      if (response is List) {
        final list = response
            .map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _mockEnrollments.addAll(list);
        return list;
      }
    } catch (_) {
      // Fallback
    }

    final result = <EnrollmentModel>[];
    for (final s in students) {
      final enr = EnrollmentModel(
        id: 'enr-${DateTime.now().millisecondsSinceEpoch}-${s['id']}',
        studentId: s['id'] ?? 'std-new',
        studentNumber: s['studentNumber'] ?? '44101099',
        studentName: s['fullName'] ?? 'طالب جديد',
        sectionId: sectionId,
        sectionName: sectionName,
        courseId: courseId,
        courseCode: courseCode,
        courseName: courseName,
        departmentName: s['departmentName'] ?? 'علوم الحاسوب',
        status: EnrollmentStatus.active,
        enrolledAt: DateTime.now(),
      );
      result.add(enr);
      _mockEnrollments.add(enr);
    }
    return result;
  }

  /// Transfers a student enrollment from one section to another
  Future<EnrollmentModel> transferStudentSection({
    required String enrollmentId,
    required String targetSectionId,
    required String targetSectionName,
  }) async {
    final payload = {
      'target_section_id': targetSectionId,
    };

    try {
      final response = await _apiClient.patch(
        '${ApiEndpoints.enrollments}/$enrollmentId/transfer',
        data: payload,
      );
      if (response is Map<String, dynamic>) {
        return EnrollmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockEnrollments.indexWhere((e) => e.id == enrollmentId);
    if (index != -1) {
      final updated = _mockEnrollments[index].copyWith(
        sectionId: targetSectionId,
        sectionName: targetSectionName,
      );
      _mockEnrollments[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'تسجيل الطالب غير موجود');
  }

  /// Drops/Withdraws a student from a section
  Future<bool> dropStudentEnrollment(String enrollmentId) async {
    try {
      await _apiClient.delete('${ApiEndpoints.enrollments}/$enrollmentId');
    } catch (_) {
      // Fallback
    }

    final index = _mockEnrollments.indexWhere((e) => e.id == enrollmentId);
    if (index != -1) {
      _mockEnrollments[index] = _mockEnrollments[index].copyWith(status: EnrollmentStatus.dropped);
      return true;
    }
    return false;
  }

  /// Exports current roster to CSV
  String exportRosterCsv(List<EnrollmentModel> enrollments) {
    final buffer = StringBuffer();
    buffer.writeln('Student Number,Full Name,Department,Course Code,Course Name,Section,Term,Status');
    for (final e in enrollments) {
      buffer.writeln('${e.studentNumber},${e.studentName},${e.departmentName},${e.courseCode},${e.courseName},${e.sectionName},${e.academicYear} - ${e.semesterName},${e.statusArabic}');
    }
    return buffer.toString();
  }
}
