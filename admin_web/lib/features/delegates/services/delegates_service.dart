import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/delegate_model.dart';

/// DelegatesService: REST API Service for Student Delegate Assignment & Permissions
class DelegatesService {
  final WebApiClient _apiClient;
  final List<DelegateModel> _mockDelegates = [
    DelegateModel(
      id: 'del-1',
      studentId: 'std-1',
      studentNumber: '44101001',
      fullName: 'أحمد محمد العولقي',
      sectionId: 'sec-01',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-01',
      courseName: 'هندسة البرمجيات المتقدمة',
      departmentName: 'علوم الحاسوب',
      boundDeviceModel: 'Samsung Galaxy A54 (SM-A546E)',
      canHostSessions: true,
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    DelegateModel(
      id: 'del-2',
      studentId: 'std-2',
      studentNumber: '44101002',
      fullName: 'سارة خالد المنصوري',
      sectionId: 'sec-02',
      sectionName: 'شعبة 02 (عملي - معمل 1)',
      courseId: 'crs-02',
      courseName: 'مختبر أمن النظم والشبكات',
      departmentName: 'علوم الحاسوب',
      boundDeviceModel: 'Xiaomi Redmi Note 12',
      canHostSessions: true,
      isActive: true,
      assignedAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
    DelegateModel(
      id: 'del-3',
      studentId: 'std-3',
      studentNumber: '44101003',
      fullName: 'عمر ياسين الحكيمي',
      sectionId: 'sec-03',
      sectionName: 'شعبة 01 (نظري)',
      courseId: 'crs-03',
      courseName: 'الذكاء الاصطناعي وتعلم الآلة',
      departmentName: 'نظم المعلومات',
      boundDeviceModel: null,
      canHostSessions: false,
      isActive: false,
      assignedAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];

  DelegatesService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of delegates with optional search and section filters
  Future<List<DelegateModel>> getDelegates({
    String? searchQuery,
    String? sectionId,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (sectionId != null && sectionId.isNotEmpty) queryParams['section_id'] = sectionId;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.delegates,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => DelegateModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => DelegateModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<DelegateModel>.from(_mockDelegates);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((d) =>
              d.fullName.toLowerCase().contains(q) ||
              d.studentNumber.toLowerCase().contains(q) ||
              d.courseName.toLowerCase().contains(q))
          .toList();
    }
    if (sectionId != null && sectionId.isNotEmpty) {
      list = list.where((d) => d.sectionId == sectionId).toList();
    }
    if (isActive != null) {
      list = list.where((d) => d.isActive == isActive).toList();
    }
    return list;
  }

  /// Assigns a student as a section delegate
  Future<DelegateModel> assignDelegate(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.delegates,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final del = DelegateModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockDelegates.add(del);
        return del;
      }
    } catch (_) {
      // Fallback
    }

    final newDel = DelegateModel(
      id: 'del-${DateTime.now().millisecondsSinceEpoch}',
      studentId: data['student_id']?.toString() ?? 'std-new',
      studentNumber: data['student_number']?.toString() ?? '44101999',
      fullName: data['full_name']?.toString() ?? 'طالب مندوب',
      sectionId: data['section_id']?.toString() ?? 'sec-01',
      sectionName: data['section_name']?.toString() ?? 'شعبة 01',
      courseId: data['course_id']?.toString() ?? 'crs-01',
      courseName: data['course_name']?.toString() ?? 'المقرر الدراسي',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      boundDeviceModel: data['bound_device_model']?.toString(),
      canHostSessions: data['can_host_sessions'] as bool? ?? true,
      isActive: data['is_active'] as bool? ?? true,
      assignedAt: DateTime.now(),
    );
    _mockDelegates.add(newDel);
    return newDel;
  }

  /// Updates an existing delegate assignment
  Future<DelegateModel> updateDelegate(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.delegates}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return DelegateModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockDelegates.indexWhere((d) => d.id == id);
    if (index != -1) {
      final current = _mockDelegates[index];
      final updated = current.copyWith(
        sectionId: data['section_id']?.toString(),
        sectionName: data['section_name']?.toString(),
        courseId: data['course_id']?.toString(),
        courseName: data['course_name']?.toString(),
        canHostSessions: data['can_host_sessions'] as bool?,
        isActive: data['is_active'] as bool?,
      );
      _mockDelegates[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'تعيين المندوب غير موجود');
  }

  /// Revokes a delegate assignment
  Future<bool> revokeDelegate(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.delegates}/$id');
      _mockDelegates.removeWhere((d) => d.id == id);
      return true;
    } catch (_) {
      _mockDelegates.removeWhere((d) => d.id == id);
      return true;
    }
  }

  /// Toggles delegate active status
  Future<bool> toggleDelegateStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.delegates}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockDelegates.indexWhere((d) => d.id == id);
    if (index != -1) {
      _mockDelegates[index] = _mockDelegates[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }

  /// Toggles local offline hosting permissions
  Future<bool> toggleHostingPermission(String id, bool canHost) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.delegates}/$id/hosting',
        data: {'can_host_sessions': canHost},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockDelegates.indexWhere((d) => d.id == id);
    if (index != -1) {
      _mockDelegates[index] = _mockDelegates[index].copyWith(canHostSessions: canHost);
      return true;
    }
    return false;
  }
}
