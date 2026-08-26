import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/delegate_assignment_model.dart';

/// DelegateAssignmentsService: REST API Service for Delegate Section Assignments
class DelegateAssignmentsService {
  final WebApiClient _apiClient;
  final List<DelegateAssignmentModel> _mockAssignments = [
    DelegateAssignmentModel(
      id: 'da-1',
      delegateId: 'del-1',
      studentNumber: '44101000',
      studentName: 'صالح عبد الله العولقي',
      courseId: 'crs-01',
      courseCode: 'CS401',
      courseName: 'هندسة البرمجيات المتقدمة',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      departmentName: 'علوم الحاسوب',
      isPrimaryDelegate: true,
      canHostOfflineSession: true,
      hardwareBound: true,
      boundDeviceId: 'dev-alpha-001',
      boundDeviceName: 'Samsung Galaxy S22',
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    DelegateAssignmentModel(
      id: 'da-2',
      delegateId: 'del-2',
      studentNumber: '44101005',
      studentName: 'محمد طه العديني',
      courseId: 'crs-02',
      courseCode: 'CS402',
      courseName: 'مختبر أمن النظم والشبكات',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      departmentName: 'نظم المعلومات',
      isPrimaryDelegate: true,
      canHostOfflineSession: true,
      hardwareBound: true,
      boundDeviceId: 'dev-alpha-002',
      boundDeviceName: 'Xiaomi 13 Pro',
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 25)),
    ),
  ];

  DelegateAssignmentsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves assignments with search and filters by section, course, or delegate
  Future<List<DelegateAssignmentModel>> getAssignments({
    String? searchQuery,
    String? sectionId,
    String? courseId,
    String? delegateId,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (sectionId != null && sectionId.isNotEmpty) queryParams['section_id'] = sectionId;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (delegateId != null && delegateId.isNotEmpty) queryParams['delegate_id'] = delegateId;

      final response = await _apiClient.get(
        ApiEndpoints.delegateAssignments,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => DelegateAssignmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => DelegateAssignmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Fallback
    }

    var list = List<DelegateAssignmentModel>.from(_mockAssignments);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((a) =>
              a.studentName.toLowerCase().contains(q) ||
              a.studentNumber.toLowerCase().contains(q) ||
              a.courseName.toLowerCase().contains(q) ||
              a.sectionName.toLowerCase().contains(q))
          .toList();
    }
    if (sectionId != null && sectionId.isNotEmpty) {
      list = list.where((a) => a.sectionId == sectionId).toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((a) => a.courseId == courseId).toList();
    }
    if (delegateId != null && delegateId.isNotEmpty) {
      list = list.where((a) => a.delegateId == delegateId).toList();
    }
    return list;
  }

  /// Checks if a section already has an assigned primary delegate
  Future<DelegateAssignmentModel?> getPrimaryDelegateForSection(String sectionId) async {
    final list = await getAssignments(sectionId: sectionId);
    return list.where((a) => a.isActive && a.isPrimaryDelegate).firstOrNull;
  }

  /// Assigns a delegate to a section
  Future<DelegateAssignmentModel> assignDelegateToSection(
      Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.delegateAssignments,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final assign = DelegateAssignmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockAssignments.add(assign);
        return assign;
      }
    } catch (_) {
      // Fallback
    }

    final newAssign = DelegateAssignmentModel(
      id: 'da-${DateTime.now().millisecondsSinceEpoch}',
      delegateId: data['delegate_id']?.toString() ?? 'del-new',
      studentNumber: data['student_number']?.toString() ?? '44101099',
      studentName: data['student_name']?.toString() ?? 'مندوب جديد',
      courseId: data['course_id']?.toString() ?? 'crs-01',
      courseCode: data['course_code']?.toString() ?? 'CS401',
      courseName: data['course_name']?.toString() ?? 'هندسة البرمجيات المتقدمة',
      sectionId: data['section_id']?.toString() ?? 'sec-01',
      sectionName: data['section_name']?.toString() ?? 'شعبة 01',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      isPrimaryDelegate: data['is_primary_delegate'] as bool? ?? true,
      canHostOfflineSession: data['can_host_offline_session'] as bool? ?? true,
      hardwareBound: data['hardware_bound'] as bool? ?? false,
      boundDeviceId: data['bound_device_id']?.toString(),
      boundDeviceName: data['bound_device_name']?.toString(),
      isActive: data['is_active'] as bool? ?? true,
      assignedAt: DateTime.now(),
    );

    // If new is primary, replace existing primary in mock
    if (newAssign.isPrimaryDelegate) {
      for (int i = 0; i < _mockAssignments.length; i++) {
        if (_mockAssignments[i].sectionId == newAssign.sectionId && _mockAssignments[i].isPrimaryDelegate) {
          _mockAssignments[i] = _mockAssignments[i].copyWith(isPrimaryDelegate: false);
        }
      }
    }

    _mockAssignments.add(newAssign);
    return newAssign;
  }

  /// Updates an assignment
  Future<DelegateAssignmentModel> updateAssignment(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.delegateAssignments}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return DelegateAssignmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      final current = _mockAssignments[index];
      final updated = current.copyWith(
        isPrimaryDelegate: data['is_primary_delegate'] as bool?,
        canHostOfflineSession: data['can_host_offline_session'] as bool?,
        isActive: data['is_active'] as bool?,
      );
      _mockAssignments[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'تكليف المندوب غير موجود');
  }

  /// Deletes an assignment
  Future<bool> deleteAssignment(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.delegateAssignments}/$id');
      _mockAssignments.removeWhere((a) => a.id == id);
      return true;
    } catch (_) {
      _mockAssignments.removeWhere((a) => a.id == id);
      return true;
    }
  }

  /// Toggles offline session hosting permission
  Future<bool> toggleHostingPermission(String id, bool canHost) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.delegateAssignments}/$id/hosting',
        data: {'can_host_offline_session': canHost},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _mockAssignments[index] =
          _mockAssignments[index].copyWith(canHostOfflineSession: canHost);
      return true;
    }
    return false;
  }

  /// Toggles assignment active status
  Future<bool> toggleActiveStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.delegateAssignments}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockAssignments.indexWhere((a) => a.id == id);
    if (index != -1) {
      _mockAssignments[index] =
          _mockAssignments[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
