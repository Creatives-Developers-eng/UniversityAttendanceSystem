import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/department_model.dart';

/// DepartmentsService: REST API Service for Academic Departments Management
class DepartmentsService {
  final WebApiClient _apiClient;
  final List<DepartmentModel> _mockDepartments = [
    const DepartmentModel(
      id: 'dept-01',
      code: 'CS',
      name: 'علوم الحاسوب',
      nameEn: 'Computer Science',
      headOfDepartment: 'د. خالد العمري',
      studentCount: 420,
      teacherCount: 14,
      isActive: true,
    ),
    const DepartmentModel(
      id: 'dept-02',
      code: 'IS',
      name: 'نظم المعلومات',
      nameEn: 'Information Systems',
      headOfDepartment: 'د. منى الشامي',
      studentCount: 380,
      teacherCount: 12,
      isActive: true,
    ),
    const DepartmentModel(
      id: 'dept-03',
      code: 'IT',
      name: 'تقنية المعلومات',
      nameEn: 'Information Technology',
      headOfDepartment: 'د. عادل القحطاني',
      studentCount: 450,
      teacherCount: 15,
      isActive: true,
    ),
    const DepartmentModel(
      id: 'dept-04',
      code: 'SE',
      name: 'هندسة البرمجيات',
      nameEn: 'Software Engineering',
      headOfDepartment: 'د. سامي العريقي',
      studentCount: 290,
      teacherCount: 10,
      isActive: false,
    ),
  ];

  DepartmentsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of departments with optional filters
  Future<List<DepartmentModel>> getDepartments({
    String? searchQuery,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.departments,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Return local fallback list during offline/mock state
    }

    var list = List<DepartmentModel>.from(_mockDepartments);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((d) =>
              d.name.toLowerCase().contains(q) ||
              d.code.toLowerCase().contains(q) ||
              (d.headOfDepartment?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    if (isActive != null) {
      list = list.where((d) => d.isActive == isActive).toList();
    }
    return list;
  }

  /// Creates a new department
  Future<DepartmentModel> createDepartment(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.departments,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final dept = DepartmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockDepartments.add(dept);
        return dept;
      }
    } catch (_) {
      // Local fallback
    }

    final newDept = DepartmentModel(
      id: 'dept-${DateTime.now().millisecondsSinceEpoch}',
      code: data['code']?.toString() ?? 'NEW',
      name: data['name']?.toString() ?? 'قسم جديد',
      nameEn: data['name_en']?.toString(),
      description: data['description']?.toString(),
      headOfDepartment: data['head_of_department']?.toString(),
      isActive: data['is_active'] as bool? ?? true,
      createdAt: DateTime.now(),
    );
    _mockDepartments.add(newDept);
    return newDept;
  }

  /// Updates an existing department
  Future<DepartmentModel> updateDepartment(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.departments}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return DepartmentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockDepartments.indexWhere((d) => d.id == id);
    if (index != -1) {
      final current = _mockDepartments[index];
      final updated = current.copyWith(
        code: data['code']?.toString(),
        name: data['name']?.toString(),
        nameEn: data['name_en']?.toString(),
        description: data['description']?.toString(),
        headOfDepartment: data['head_of_department']?.toString(),
        isActive: data['is_active'] as bool?,
      );
      _mockDepartments[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'القسم المطلوب غير موجود');
  }

  /// Deletes a department
  Future<bool> deleteDepartment(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.departments}/$id');
      _mockDepartments.removeWhere((d) => d.id == id);
      return true;
    } catch (_) {
      _mockDepartments.removeWhere((d) => d.id == id);
      return true;
    }
  }

  /// Toggles active status of department
  Future<bool> toggleStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.departments}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockDepartments.indexWhere((d) => d.id == id);
    if (index != -1) {
      _mockDepartments[index] = _mockDepartments[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
