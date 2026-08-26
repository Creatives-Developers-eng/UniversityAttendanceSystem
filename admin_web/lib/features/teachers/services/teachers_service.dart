import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/teacher_model.dart';

/// TeachersService: REST API Service for Teaching Staff Management
class TeachersService {
  final WebApiClient _apiClient;
  final List<TeacherModel> _mockTeachers = [
    const TeacherModel(
      id: 'tch-1',
      teacherNumber: 'EMP-1001',
      fullName: 'أ.د. عبد الرحمن الحمادي',
      email: 'a.alhammadi@university.edu',
      phone: '+967771122334',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      academicTitle: 'أستاذ دكتور',
      teacherType: 'THEORETICAL',
      assignedSectionsCount: 3,
      isActive: true,
    ),
    const TeacherModel(
      id: 'tch-2',
      teacherNumber: 'EMP-1002',
      fullName: 'د. هاني اليافعي',
      email: 'h.alyafei@university.edu',
      phone: '+967772233445',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      academicTitle: 'أستاذ مشارك',
      teacherType: 'BOTH',
      assignedSectionsCount: 4,
      isActive: true,
    ),
    const TeacherModel(
      id: 'tch-3',
      teacherNumber: 'EMP-1003',
      fullName: 'م. مروان القدسي',
      email: 'm.alqudsi@university.edu',
      phone: '+967773344556',
      departmentId: 'dept-02',
      departmentName: 'نظم المعلومات',
      academicTitle: 'معيد / مدرس عملي',
      teacherType: 'PRACTICAL',
      assignedSectionsCount: 2,
      isActive: true,
    ),
    const TeacherModel(
      id: 'tch-4',
      teacherNumber: 'EMP-1004',
      fullName: 'د. سارة المنصوري',
      email: 's.almansouri@university.edu',
      phone: '+967774455667',
      departmentId: 'dept-03',
      departmentName: 'هندسة البرمجيات',
      academicTitle: 'أستاذ مساعد',
      teacherType: 'THEORETICAL',
      assignedSectionsCount: 3,
      isActive: true,
    ),
    const TeacherModel(
      id: 'tch-5',
      teacherNumber: 'EMP-1005',
      fullName: 'م. حسام الشرجبي',
      email: 'h.alsharjabi@university.edu',
      phone: '+967775566778',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      academicTitle: 'معيد / مدرس عملي',
      teacherType: 'PRACTICAL',
      assignedSectionsCount: 0,
      isActive: false,
    ),
  ];

  TeachersService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of teachers with optional search and filters
  Future<List<TeacherModel>> getTeachers({
    String? searchQuery,
    String? departmentId,
    String? teacherType,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (departmentId != null && departmentId.isNotEmpty) queryParams['department_id'] = departmentId;
      if (teacherType != null && teacherType.isNotEmpty) queryParams['teacher_type'] = teacherType;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.teachers,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => TeacherModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => TeacherModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<TeacherModel>.from(_mockTeachers);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((t) =>
              t.fullName.toLowerCase().contains(q) ||
              t.teacherNumber.toLowerCase().contains(q) ||
              t.email.toLowerCase().contains(q))
          .toList();
    }
    if (departmentId != null && departmentId.isNotEmpty) {
      list = list.where((t) => t.departmentId == departmentId).toList();
    }
    if (teacherType != null && teacherType.isNotEmpty) {
      list = list.where((t) => t.teacherType == teacherType || (teacherType == 'PRACTICAL' && t.isPractical) || (teacherType == 'THEORETICAL' && t.isTheoretical)).toList();
    }
    if (isActive != null) {
      list = list.where((t) => t.isActive == isActive).toList();
    }
    return list;
  }

  /// Retrieves teacher by ID
  Future<TeacherModel> getTeacherById(String id) async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.teachers}/$id');
      if (response is Map<String, dynamic>) {
        return TeacherModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    return _mockTeachers.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const ApiException(message: 'عضو هيئة التدريس غير موجود'),
    );
  }

  /// Creates a new teacher
  Future<TeacherModel> createTeacher(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.teachers,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final tch = TeacherModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockTeachers.add(tch);
        return tch;
      }
    } catch (_) {
      // Fallback
    }

    final newTch = TeacherModel(
      id: 'tch-${DateTime.now().millisecondsSinceEpoch}',
      teacherNumber: data['teacher_number']?.toString() ?? 'EMP-NEW',
      fullName: data['full_name']?.toString() ?? 'عضو هيئة تدريس جديد',
      email: data['email']?.toString() ?? 'teacher@university.edu',
      phone: data['phone']?.toString() ?? '',
      departmentId: data['department_id']?.toString() ?? 'dept-01',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      academicTitle: data['academic_title']?.toString() ?? 'أستاذ مساعد',
      teacherType: data['teacher_type']?.toString().toUpperCase() ?? 'THEORETICAL',
      assignedSectionsCount: 0,
      isActive: data['is_active'] as bool? ?? true,
      createdAt: DateTime.now(),
    );
    _mockTeachers.add(newTch);
    return newTch;
  }

  /// Updates an existing teacher
  Future<TeacherModel> updateTeacher(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.teachers}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return TeacherModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockTeachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      final current = _mockTeachers[index];
      final updated = current.copyWith(
        teacherNumber: data['teacher_number']?.toString(),
        fullName: data['full_name']?.toString(),
        email: data['email']?.toString(),
        phone: data['phone']?.toString(),
        departmentId: data['department_id']?.toString(),
        departmentName: data['department_name']?.toString(),
        academicTitle: data['academic_title']?.toString(),
        teacherType: data['teacher_type']?.toString(),
        isActive: data['is_active'] as bool?,
      );
      _mockTeachers[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'عضو هيئة التدريس غير موجود');
  }

  /// Deletes a teacher
  Future<bool> deleteTeacher(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.teachers}/$id');
      _mockTeachers.removeWhere((t) => t.id == id);
      return true;
    } catch (_) {
      _mockTeachers.removeWhere((t) => t.id == id);
      return true;
    }
  }

  /// Toggles active status
  Future<bool> toggleTeacherStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.teachers}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockTeachers.indexWhere((t) => t.id == id);
    if (index != -1) {
      _mockTeachers[index] = _mockTeachers[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
