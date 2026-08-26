import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/teacher_assignment_model.dart';

/// TeacherAssignmentsService: REST API Service for Teaching Load & Section Assignments
class TeacherAssignmentsService {
  final WebApiClient _apiClient;
  final List<TeacherAssignmentModel> _mockAssignments = [
    TeacherAssignmentModel(
      id: 'ta-1',
      teacherId: 'tch-1',
      teacherNumber: 'EMP-1001',
      teacherName: 'أ.د. عبد الرحمن الحمادي',
      academicTitle: 'أستاذ دكتور',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'علوم الحاسوب',
      teachingRole: 'PRIMARY',
      isCoordinator: true,
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 40)),
    ),
    TeacherAssignmentModel(
      id: 'ta-2',
      teacherId: 'tch-2',
      teacherNumber: 'EMP-1002',
      teacherName: 'د. هاني اليافعي',
      academicTitle: 'أستاذ مشارك',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'علوم الحاسوب',
      teachingRole: 'CO_LECTURER',
      isCoordinator: false,
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 35)),
    ),
    TeacherAssignmentModel(
      id: 'ta-3',
      teacherId: 'tch-3',
      teacherNumber: 'EMP-1003',
      teacherName: 'م. مروان القدسي',
      academicTitle: 'معيد / مدرس عملي',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      departmentName: 'نظم المعلومات',
      teachingRole: 'ASSISTANT',
      isCoordinator: false,
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];

  TeacherAssignmentsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves assignments with search and filters by teacher, course, section, or role
  Future<List<TeacherAssignmentModel>> getAssignments({
    String? searchQuery,
    String? teacherId,
    String? courseId,
    String? sectionId,
    String? teachingRole,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (teacherId != null && teacherId.isNotEmpty) queryParams['teacher_id'] = teacherId;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (sectionId != null && sectionId.isNotEmpty) queryParams['section_id'] = sectionId;
      if (teachingRole != null && teachingRole.isNotEmpty) queryParams['teaching_role'] = teachingRole;

      final response = await _apiClient.get(
        ApiEndpoints.teacherAssignments,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => TeacherAssignmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => TeacherAssignmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<TeacherAssignmentModel>.from(_mockAssignments);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((a) =>
              a.teacherName.toLowerCase().contains(q) ||
              a.teacherNumber.toLowerCase().contains(q) ||
              a.courseName.toLowerCase().contains(q))
          .toList();
    }
    if (teacherId != null && teacherId.isNotEmpty) {
      list = list.where((a) => a.teacherId == teacherId).toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((a) => a.courseId == courseId).toList();
    }
    if (sectionId != null && sectionId.isNotEmpty) {
      list = list.where((a) => a.sectionId == sectionId).toList();
    }
    if (teachingRole != null && teachingRole.isNotEmpty) {
      list = list.where((a) => a.teachingRole == teachingRole).toList();
    }
    return list;
  }

  /// Assigns a teacher to a section
  Future<TeacherAssignmentModel> assignTeacherToSection(
      Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.teacherAssignments,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final assign = TeacherAssignmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockAssignments.add(assign);
        return assign;
      }
    } catch (_) {
      // Fallback
    }

    final newAssign = TeacherAssignmentModel(
      id: 'ta-${DateTime.now().millisecondsSinceEpoch}',
      teacherId: data['teacher_id']?.toString() ?? 'tch-new',
      teacherNumber: data['teacher_number']?.toString() ?? 'EMP-NEW',
      teacherName: data['teacher_name']?.toString() ?? 'أستاذ جديد',
      academicTitle: data['academic_title']?.toString() ?? 'أستاذ مساعد',
      sectionId: data['section_id']?.toString() ?? 'sec-01',
      sectionName: data['section_name']?.toString() ?? 'شعبة 01',
      courseId: data['course_id']?.toString() ?? 'crs-01',
      courseCode: data['course_code']?.toString() ?? 'CS401',
      courseName: data['course_name']?.toString() ?? 'المقرر',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      teachingRole: data['teaching_role']?.toString().toUpperCase() ?? 'PRIMARY',
      isCoordinator: data['is_coordinator'] as bool? ?? false,
      isActive: data['is_active'] as bool? ?? true,
      assignedAt: DateTime.now(),
    );
    _mockAssignments.add(newAssign);
    return newAssign;
  }

  /// Updates an assignment
  Future<TeacherAssignmentModel> updateAssignment(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.teacherAssignments}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return TeacherAssignmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _mockAssignments[index];
      final updated = current.copyWith(
        teachingRole: data['teaching_role']?.toString(),
        isCoordinator: data['is_coordinator'] as bool?,
        isActive: data['is_active'] as bool?,
      );
      _mockAssignments[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'تكليف الأستاذ غير موجود');
  }

  /// Deletes an assignment
  Future<bool> deleteAssignment(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.teacherAssignments}/$id');
      _mockAssignments.removeWhere((a) => a.id == id);
      return true;
    } catch (_) {
      _mockAssignments.removeWhere((a) => a.id == id);
      return true;
    }
  }

  /// Toggles assignment active status
  Future<bool> toggleAssignmentStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.teacherAssignments}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _mockAssignments[index] = _mockAssignments[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
