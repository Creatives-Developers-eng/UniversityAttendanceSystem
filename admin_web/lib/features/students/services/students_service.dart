import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/student_model.dart';

/// StudentsService: REST API Service for Student Accounts Management & Device Security
class StudentsService {
  final WebApiClient _apiClient;
  final List<StudentModel> _mockStudents = [
    const StudentModel(
      id: 'std-1',
      studentNumber: '44101001',
      fullName: 'أحمد محمد العولقي',
      email: 'ahmed.awlaqi@univ.edu',
      phone: '+967771234567',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      level: 4,
      hasBiometricTemplate: true,
      hasBoundDevice: true,
      boundDeviceId: 'dev-pixel-7-abc',
      boundDeviceName: 'Google Pixel 7 Pro',
      isActive: true,
    ),
    const StudentModel(
      id: 'std-2',
      studentNumber: '44101002',
      fullName: 'بلال خالد الشامي',
      email: 'belal.shami@univ.edu',
      phone: '+967772345678',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      level: 4,
      hasBiometricTemplate: true,
      hasBoundDevice: true,
      boundDeviceId: 'dev-samsung-s23-xyz',
      boundDeviceName: 'Samsung Galaxy S23',
      isActive: true,
    ),
    const StudentModel(
      id: 'std-3',
      studentNumber: '44101003',
      fullName: 'جمال ناصر الريمي',
      email: 'jamal.reemi@univ.edu',
      phone: '+967773456789',
      departmentId: 'dept-02',
      departmentName: 'نظم المعلومات',
      level: 3,
      hasBiometricTemplate: false,
      hasBoundDevice: false,
      isActive: true,
    ),
    const StudentModel(
      id: 'std-4',
      studentNumber: '44101004',
      fullName: 'حسين طارق اليافعي',
      email: 'hussein.yafei@univ.edu',
      phone: '+967774567890',
      departmentId: 'dept-03',
      departmentName: 'هندسة البرمجيات',
      level: 2,
      hasBiometricTemplate: true,
      hasBoundDevice: false,
      isActive: true,
    ),
    const StudentModel(
      id: 'std-5',
      studentNumber: '44101005',
      fullName: 'رامي عادل الحداد',
      email: 'rami.haddad@univ.edu',
      phone: '+967775678901',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      level: 1,
      hasBiometricTemplate: false,
      hasBoundDevice: false,
      isActive: false,
    ),
  ];

  StudentsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of students with optional filtering and pagination
  Future<List<StudentModel>> getStudents({
    String? searchQuery,
    String? departmentId,
    int? level,
    bool? isActive,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (departmentId != null && departmentId.isNotEmpty) queryParams['department_id'] = departmentId;
      if (level != null) queryParams['level'] = level;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.students,
        queryParameters: queryParams,
      );

      if (response is List) {
        return response
            .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<StudentModel>.from(_mockStudents);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((s) =>
              s.fullName.toLowerCase().contains(q) ||
              s.studentNumber.toLowerCase().contains(q) ||
              s.email.toLowerCase().contains(q))
          .toList();
    }
    if (departmentId != null && departmentId.isNotEmpty) {
      list = list.where((s) => s.departmentId == departmentId).toList();
    }
    if (level != null) {
      list = list.where((s) => s.level == level).toList();
    }
    if (isActive != null) {
      list = list.where((s) => s.isActive == isActive).toList();
    }
    return list;
  }

  /// Retrieves student details by ID
  Future<StudentModel> getStudentById(String id) async {
    try {
      final response = await _apiClient.get('${ApiEndpoints.students}/$id');
      if (response is Map<String, dynamic>) {
        return StudentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final student = _mockStudents.firstWhere(
      (s) => s.id == id,
      orElse: () => throw const ApiException(message: 'الطالب غير موجود'),
    );
    return student;
  }

  /// Creates a new student
  Future<StudentModel> createStudent(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.students,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final std = StudentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockStudents.add(std);
        return std;
      }
    } catch (_) {
      // Local fallback
    }

    final newStd = StudentModel(
      id: 'std-${DateTime.now().millisecondsSinceEpoch}',
      studentNumber: data['student_number']?.toString() ?? '44101999',
      fullName: data['full_name']?.toString() ?? 'طالب جديد',
      email: data['email']?.toString() ?? 'student@univ.edu',
      phone: data['phone']?.toString() ?? '',
      departmentId: data['department_id']?.toString() ?? 'dept-01',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      level: (data['level'] as num?)?.toInt() ?? 1,
      hasBiometricTemplate: false,
      hasBoundDevice: false,
      isActive: data['is_active'] as bool? ?? true,
      createdAt: DateTime.now(),
    );
    _mockStudents.add(newStd);
    return newStd;
  }

  /// Updates an existing student
  Future<StudentModel> updateStudent(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.students}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return StudentModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockStudents.indexWhere((s) => s.id == id);
    if (index != -1) {
      final current = _mockStudents[index];
      final updated = current.copyWith(
        studentNumber: data['student_number']?.toString(),
        fullName: data['full_name']?.toString(),
        email: data['email']?.toString(),
        phone: data['phone']?.toString(),
        departmentId: data['department_id']?.toString(),
        departmentName: data['department_name']?.toString(),
        level: (data['level'] as num?)?.toInt(),
        isActive: data['is_active'] as bool?,
      );
      _mockStudents[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'الطالب غير موجود');
  }

  /// Deletes a student
  Future<bool> deleteStudent(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.students}/$id');
      _mockSectionsRemoval(id);
      return true;
    } catch (_) {
      _mockSectionsRemoval(id);
      return true;
    }
  }

  void _mockSectionsRemoval(String id) {
    _mockStudents.removeWhere((s) => s.id == id);
  }

  /// Toggles active status of a student
  Future<bool> toggleStudentStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.students}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockStudents.indexWhere((s) => s.id == id);
    if (index != -1) {
      _mockStudents[index] = _mockStudents[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }

  /// Resets the student's bound device (allows logging in from a new device)
  Future<bool> resetStudentDevice(String id) async {
    try {
      await _apiClient.post('${ApiEndpoints.students}/$id/reset-device');
    } catch (_) {
      // Fallback
    }

    final index = _mockStudents.indexWhere((s) => s.id == id);
    if (index != -1) {
      _mockStudents[index] = _mockStudents[index].copyWith(
        hasBoundDevice: false,
        boundDeviceId: null,
        boundDeviceName: null,
      );
      return true;
    }
    return false;
  }

  /// Resets the student's biometric template (requires re-enrolling)
  Future<bool> resetStudentBiometrics(String id) async {
    try {
      await _apiClient.post('${ApiEndpoints.students}/$id/reset-biometrics');
    } catch (_) {
      // Fallback
    }

    final index = _mockStudents.indexWhere((s) => s.id == id);
    if (index != -1) {
      _mockStudents[index] = _mockStudents[index].copyWith(
        hasBiometricTemplate: false,
      );
      return true;
    }
    return false;
  }
}
