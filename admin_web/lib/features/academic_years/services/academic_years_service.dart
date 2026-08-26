import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/academic_year_model.dart';

/// AcademicYearsService: REST API Service for Academic Years Management
class AcademicYearsService {
  final WebApiClient _apiClient;
  final List<AcademicYearModel> _mockYears = [
    AcademicYearModel(
      id: 'year-2025-2026',
      name: 'العام الجامعي 2025-2026',
      code: 'AY-25-26',
      startDate: DateTime(2025, 9, 1),
      endDate: DateTime(2026, 6, 30),
      isCurrent: true,
      isActive: true,
      semestersCount: 2,
    ),
    AcademicYearModel(
      id: 'year-2024-2025',
      name: 'العام الجامعي 2024-2025',
      code: 'AY-24-25',
      startDate: DateTime(2024, 9, 1),
      endDate: DateTime(2025, 6, 30),
      isCurrent: false,
      isActive: false,
      semestersCount: 2,
    ),
    AcademicYearModel(
      id: 'year-2026-2027',
      name: 'العام الجامعي 2026-2027 (مخطط)',
      code: 'AY-26-27',
      startDate: DateTime(2026, 9, 1),
      endDate: DateTime(2027, 6, 30),
      isCurrent: false,
      isActive: true,
      semestersCount: 2,
    ),
  ];

  AcademicYearsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of academic years
  Future<List<AcademicYearModel>> getAcademicYears() async {
    try {
      final response = await _apiClient.get(ApiEndpoints.academicYears);
      if (response is List) {
        return response
            .map((e) => AcademicYearModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => AcademicYearModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Return local fallback list
    }
    return List<AcademicYearModel>.from(_mockYears);
  }

  /// Creates a new academic year
  Future<AcademicYearModel> createAcademicYear(Map<String, dynamic> data) async {
    final isCurrent = data['is_current'] as bool? ?? false;
    if (isCurrent) {
      for (int i = 0; i < _mockYears.length; i++) {
        _mockYears[i] = _mockYears[i].copyWith(isCurrent: false);
      }
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.academicYears,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final year = AcademicYearModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockYears.add(year);
        return year;
      }
    } catch (_) {
      // Local fallback
    }

    final newYear = AcademicYearModel(
      id: 'year-${DateTime.now().millisecondsSinceEpoch}',
      name: data['name']?.toString() ?? 'عام جامعي جديد',
      code: data['code']?.toString() ?? 'AY-NEW',
      startDate: data['start_date'] != null
          ? DateTime.parse(data['start_date'].toString())
          : DateTime.now(),
      endDate: data['end_date'] != null
          ? DateTime.parse(data['end_date'].toString())
          : DateTime.now().add(const Duration(days: 300)),
      isCurrent: isCurrent,
      isActive: data['is_active'] as bool? ?? true,
      semestersCount: (data['semesters_count'] as num?)?.toInt() ?? 2,
      createdAt: DateTime.now(),
    );
    _mockYears.add(newYear);
    return newYear;
  }

  /// Updates an academic year
  Future<AcademicYearModel> updateAcademicYear(
      String id, Map<String, dynamic> data) async {
    final isCurrent = data['is_current'] as bool?;
    if (isCurrent == true) {
      for (int i = 0; i < _mockYears.length; i++) {
        if (_mockYears[i].id != id) {
          _mockYears[i] = _mockYears[i].copyWith(isCurrent: false);
        }
      }
    }

    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.academicYears}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return AcademicYearModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockYears.indexWhere((y) => y.id == id);
    if (index != -1) {
      final current = _mockYears[index];
      final updated = current.copyWith(
        name: data['name']?.toString(),
        code: data['code']?.toString(),
        startDate: data['start_date'] != null
            ? DateTime.parse(data['start_date'].toString())
            : null,
        endDate: data['end_date'] != null
            ? DateTime.parse(data['end_date'].toString())
            : null,
        isCurrent: isCurrent,
        isActive: data['is_active'] as bool?,
        semestersCount: (data['semesters_count'] as num?)?.toInt(),
      );
      _mockYears[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'العام الجامعي المطلوب غير موجود');
  }

  /// Sets an academic year as the single active/current year
  Future<bool> setCurrentAcademicYear(String id) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.academicYears}/$id/set-current',
      );
    } catch (_) {
      // Local fallback
    }

    for (int i = 0; i < _mockYears.length; i++) {
      final isTarget = _mockYears[i].id == id;
      _mockYears[i] = _mockYears[i].copyWith(
        isCurrent: isTarget,
        isActive: isTarget ? true : _mockYears[i].isActive,
      );
    }
    return true;
  }

  /// Deletes an academic year
  Future<bool> deleteAcademicYear(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.academicYears}/$id');
      _mockYears.removeWhere((y) => y.id == id);
      return true;
    } catch (_) {
      _mockYears.removeWhere((y) => y.id == id);
      return true;
    }
  }
}
