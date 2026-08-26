import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/section_model.dart';

/// SectionsService: REST API Service for Academic Sections Management
class SectionsService {
  final WebApiClient _apiClient;
  final List<SectionModel> _mockSections = [
    const SectionModel(
      id: 'sec-cs101-01',
      code: 'SEC-01',
      name: 'الشعبة الأولى - نظري',
      courseId: 'course-cs-101',
      courseName: 'مقدمة في البرمجة المتقدمة',
      sectionType: 'THEORY',
      capacity: 60,
      enrolledCount: 52,
      classroom: 'مدرج ابن الهيثم (A1)',
      scheduleDay: 'الأحد / الثلاثاء',
      scheduleTime: '08:00 - 09:30',
      isActive: true,
    ),
    const SectionModel(
      id: 'sec-cs101-lab1',
      code: 'LAB-01',
      name: 'مجموعة العملي (أ)',
      courseId: 'course-cs-101',
      courseName: 'مقدمة في البرمجة المتقدمة',
      sectionType: 'PRACTICAL',
      capacity: 30,
      enrolledCount: 26,
      classroom: 'معمل الحاسوب (Lab 3)',
      scheduleDay: 'الإثنين',
      scheduleTime: '10:00 - 12:00',
      isActive: true,
    ),
    const SectionModel(
      id: 'sec-cs201-01',
      code: 'SEC-01',
      name: 'الشعبة الأولى - نظري',
      courseId: 'course-cs-201',
      courseName: 'هياكل البيانات والخوارزميات',
      sectionType: 'THEORY',
      capacity: 55,
      enrolledCount: 48,
      classroom: 'قاعة الخوارزمي (B2)',
      scheduleDay: 'السبت / الإثنين',
      scheduleTime: '10:00 - 11:30',
      isActive: true,
    ),
    const SectionModel(
      id: 'sec-is202-01',
      code: 'SEC-01',
      name: 'الشعبة العامة',
      courseId: 'course-is-202',
      courseName: 'قواعد البيانات ونظم المعلومات',
      sectionType: 'THEORY',
      capacity: 50,
      enrolledCount: 45,
      classroom: 'مدرج C1',
      scheduleDay: 'الأربعاء',
      scheduleTime: '08:00 - 11:00',
      isActive: true,
    ),
  ];

  SectionsService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of sections with optional search and filters
  Future<List<SectionModel>> getSections({
    String? searchQuery,
    String? courseId,
    String? sectionType,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (courseId != null && courseId.isNotEmpty) queryParams['course_id'] = courseId;
      if (sectionType != null && sectionType.isNotEmpty) queryParams['section_type'] = sectionType;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.sections,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<SectionModel>.from(_mockSections);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.code.toLowerCase().contains(q) ||
              s.courseName.toLowerCase().contains(q) ||
              (s.classroom?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    if (courseId != null && courseId.isNotEmpty) {
      list = list.where((s) => s.courseId == courseId).toList();
    }
    if (sectionType != null && sectionType.isNotEmpty) {
      list = list.where((s) => s.sectionType == sectionType).toList();
    }
    if (isActive != null) {
      list = list.where((s) => s.isActive == isActive).toList();
    }
    return list;
  }

  /// Creates a new section
  Future<SectionModel> createSection(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.sections,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final sec = SectionModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockSections.add(sec);
        return sec;
      }
    } catch (_) {
      // Local fallback
    }

    final newSec = SectionModel(
      id: 'sec-${DateTime.now().millisecondsSinceEpoch}',
      code: data['code']?.toString() ?? 'SEC-NEW',
      name: data['name']?.toString() ?? 'شعبة دراسية جديدة',
      courseId: data['course_id']?.toString() ?? 'course-cs-101',
      courseName: data['course_name']?.toString() ?? 'مقرر دراسي',
      sectionType: data['section_type']?.toString().toUpperCase() ?? 'THEORY',
      capacity: (data['capacity'] as num?)?.toInt() ?? 50,
      enrolledCount: 0,
      classroom: data['classroom']?.toString(),
      scheduleDay: data['schedule_day']?.toString(),
      scheduleTime: data['schedule_time']?.toString(),
      isActive: data['is_active'] as bool? ?? true,
      createdAt: DateTime.now(),
    );
    _mockSections.add(newSec);
    return newSec;
  }

  /// Updates an existing section
  Future<SectionModel> updateSection(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.sections}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return SectionModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockSections.indexWhere((s) => s.id == id);
    if (index != -1) {
      final current = _mockSections[index];
      final updated = current.copyWith(
        code: data['code']?.toString(),
        name: data['name']?.toString(),
        courseId: data['course_id']?.toString(),
        courseName: data['course_name']?.toString(),
        sectionType: data['section_type']?.toString(),
        capacity: (data['capacity'] as num?)?.toInt(),
        classroom: data['classroom']?.toString(),
        scheduleDay: data['schedule_day']?.toString(),
        scheduleTime: data['schedule_time']?.toString(),
        isActive: data['is_active'] as bool?,
      );
      _mockSections[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'الشعبة المطلوبة غير موجودة');
  }

  /// Deletes a section
  Future<bool> deleteSection(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.sections}/$id');
      _mockSections.removeWhere((s) => s.id == id);
      return true;
    } catch (_) {
      _mockSections.removeWhere((s) => s.id == id);
      return true;
    }
  }

  /// Toggles active status of a section
  Future<bool> toggleStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.sections}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockSections.indexWhere((s) => s.id == id);
    if (index != -1) {
      _mockSections[index] = _mockSections[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
