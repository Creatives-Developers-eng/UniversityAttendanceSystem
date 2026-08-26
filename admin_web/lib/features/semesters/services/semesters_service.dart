import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/semester_model.dart';

/// SemestersService: REST API Service for Semesters Management
class SemestersService {
  final WebApiClient _apiClient;
  final List<SemesterModel> _mockSemesters = [
    SemesterModel(
      id: 'sem-2025-1',
      academicYearId: 'year-2025-2026',
      academicYearName: 'العام الجامعي 2025-2026',
      code: 'SEM-25-1',
      name: 'الفصل الدراسي الأول',
      termNumber: 1,
      startDate: DateTime(2025, 9, 1),
      endDate: DateTime(2026, 1, 20),
      isCurrent: true,
      isActive: true,
      totalCourses: 36,
    ),
    SemesterModel(
      id: 'sem-2025-2',
      academicYearId: 'year-2025-2026',
      academicYearName: 'العام الجامعي 2025-2026',
      code: 'SEM-25-2',
      name: 'الفصل الدراسي الثاني',
      termNumber: 2,
      startDate: DateTime(2026, 2, 5),
      endDate: DateTime(2026, 6, 20),
      isCurrent: false,
      isActive: true,
      totalCourses: 34,
    ),
    SemesterModel(
      id: 'sem-2025-3',
      academicYearId: 'year-2025-2026',
      academicYearName: 'العام الجامعي 2025-2026',
      code: 'SEM-25-SUMMER',
      name: 'الفصل الدراسي الصيفي',
      termNumber: 3,
      startDate: DateTime(2026, 7, 1),
      endDate: DateTime(2026, 8, 25),
      isCurrent: false,
      isActive: false,
      totalCourses: 8,
    ),
  ];

  SemestersService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of semesters with optional filters
  Future<List<SemesterModel>> getSemesters({
    String? academicYearId,
    bool? isCurrent,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (academicYearId != null) queryParams['academic_year_id'] = academicYearId;
      if (isCurrent != null) queryParams['is_current'] = isCurrent;

      final response = await _apiClient.get(
        ApiEndpoints.semesters,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => SemesterModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => SemesterModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<SemesterModel>.from(_mockSemesters);
    if (academicYearId != null && academicYearId.isNotEmpty) {
      list = list.where((s) => s.academicYearId == academicYearId).toList();
    }
    if (isCurrent != null) {
      list = list.where((s) => s.isCurrent == isCurrent).toList();
    }
    return list;
  }

  /// Creates a new semester
  Future<SemesterModel> createSemester(Map<String, dynamic> data) async {
    final isCurrent = data['is_current'] as bool? ?? false;
    if (isCurrent) {
      for (int i = 0; i < _mockSemesters.length; i++) {
        _mockSemesters[i] = _mockSemesters[i].copyWith(isCurrent: false);
      }
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.semesters,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final sem = SemesterModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockSemesters.add(sem);
        return sem;
      }
    } catch (_) {
      // Local fallback
    }

    final newSem = SemesterModel(
      id: 'sem-${DateTime.now().millisecondsSinceEpoch}',
      academicYearId: data['academic_year_id']?.toString() ?? 'year-2025-2026',
      academicYearName: data['academic_year_name']?.toString() ?? 'العام الجامعي 2025-2026',
      code: data['code']?.toString() ?? 'SEM-NEW',
      name: data['name']?.toString() ?? 'فصل دراسي جديد',
      termNumber: (data['term_number'] as num?)?.toInt() ?? 1,
      startDate: data['start_date'] != null
          ? DateTime.parse(data['start_date'].toString())
          : DateTime.now(),
      endDate: data['end_date'] != null
          ? DateTime.parse(data['end_date'].toString())
          : DateTime.now().add(const Duration(days: 120)),
      isCurrent: isCurrent,
      isActive: data['is_active'] as bool? ?? true,
      totalCourses: 0,
      createdAt: DateTime.now(),
    );
    _mockSemesters.add(newSem);
    return newSem;
  }

  /// Updates an existing semester
  Future<SemesterModel> updateSemester(
      String id, Map<String, dynamic> data) async {
    final isCurrent = data['is_current'] as bool?;
    if (isCurrent == true) {
      for (int i = 0; i < _mockSemesters.length; i++) {
        if (_mockSemesters[i].id != id) {
          _mockSemesters[i] = _mockSemesters[i].copyWith(isCurrent: false);
        }
      }
    }

    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.semesters}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return SemesterModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockSemesters.indexWhere((s) => s.id == id);
    if (index != -1) {
      final current = _mockSemesters[index];
      final updated = current.copyWith(
        academicYearId: data['academic_year_id']?.toString(),
        academicYearName: data['academic_year_name']?.toString(),
        code: data['code']?.toString(),
        name: data['name']?.toString(),
        termNumber: (data['term_number'] as num?)?.toInt(),
        startDate: data['start_date'] != null
            ? DateTime.parse(data['start_date'].toString())
            : null,
        endDate: data['end_date'] != null
            ? DateTime.parse(data['end_date'].toString())
            : null,
        isCurrent: isCurrent,
        isActive: data['is_active'] as bool?,
      );
      _mockSemesters[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'الفصل الدراسي المطلوب غير موجود');
  }

  /// Sets a semester as the current active semester
  Future<bool> setCurrentSemester(String id) async {
    try {
      await _apiClient.patch('${ApiEndpoints.semesters}/$id/set-current');
    } catch (_) {
      // Local fallback
    }

    for (int i = 0; i < _mockSemesters.length; i++) {
      final isTarget = _mockSemesters[i].id == id;
      _mockSemesters[i] = _mockSemesters[i].copyWith(
        isCurrent: isTarget,
        isActive: isTarget ? true : _mockSemesters[i].isActive,
      );
    }
    return true;
  }

  /// Deletes a semester
  Future<bool> deleteSemester(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.semesters}/$id');
      _mockSemesters.removeWhere((s) => s.id == id);
      return true;
    } catch (_) {
      _mockSemesters.removeWhere((s) => s.id == id);
      return true;
    }
  }
}
