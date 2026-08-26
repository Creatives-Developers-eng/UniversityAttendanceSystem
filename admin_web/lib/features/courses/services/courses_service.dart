import '../../../core/api/web_api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../models/course_model.dart';

/// CoursesService: REST API Service for Academic Courses Management
class CoursesService {
  final WebApiClient _apiClient;
  final List<CourseModel> _mockCourses = [
    const CourseModel(
      id: 'course-cs-101',
      code: 'CS101',
      name: 'مقدمة في البرمجة المتقدمة',
      nameEn: 'Introduction to Advanced Programming',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      creditHours: 3,
      lectureHours: 2,
      labHours: 2,
      level: 1,
      isActive: true,
    ),
    const CourseModel(
      id: 'course-cs-201',
      code: 'CS201',
      name: 'هياكل البيانات والخوارزميات',
      nameEn: 'Data Structures and Algorithms',
      departmentId: 'dept-01',
      departmentName: 'علوم الحاسوب',
      creditHours: 4,
      lectureHours: 3,
      labHours: 2,
      level: 2,
      isActive: true,
    ),
    const CourseModel(
      id: 'course-is-202',
      code: 'IS202',
      name: 'قواعد البيانات ونظم المعلومات',
      nameEn: 'Database Systems & IS',
      departmentId: 'dept-02',
      departmentName: 'نظم المعلومات',
      creditHours: 3,
      lectureHours: 2,
      labHours: 2,
      level: 2,
      isActive: true,
    ),
    const CourseModel(
      id: 'course-it-301',
      code: 'IT301',
      name: 'شبكات الحاسوب والأمن السيبراني',
      nameEn: 'Computer Networks & Security',
      departmentId: 'dept-03',
      departmentName: 'تقنية المعلومات',
      creditHours: 3,
      lectureHours: 2,
      labHours: 2,
      level: 3,
      isActive: true,
    ),
    const CourseModel(
      id: 'course-se-401',
      code: 'SE401',
      name: 'هندسة البرمجيات المتقدمة',
      nameEn: 'Advanced Software Engineering',
      departmentId: 'dept-04',
      departmentName: 'هندسة البرمجيات',
      creditHours: 3,
      lectureHours: 3,
      labHours: 0,
      level: 4,
      isActive: false,
    ),
  ];

  CoursesService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves list of courses with optional search and filters
  Future<List<CourseModel>> getCourses({
    String? searchQuery,
    String? departmentId,
    int? level,
    bool? isActive,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (departmentId != null && departmentId.isNotEmpty) queryParams['department_id'] = departmentId;
      if (level != null) queryParams['level'] = level;
      if (isActive != null) queryParams['is_active'] = isActive;

      final response = await _apiClient.get(
        ApiEndpoints.courses,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<CourseModel>.from(_mockCourses);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              (c.nameEn?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    if (departmentId != null && departmentId.isNotEmpty) {
      list = list.where((c) => c.departmentId == departmentId).toList();
    }
    if (level != null) {
      list = list.where((c) => c.level == level).toList();
    }
    if (isActive != null) {
      list = list.where((c) => c.isActive == isActive).toList();
    }
    return list;
  }

  /// Creates a new course
  Future<CourseModel> createCourse(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        ApiEndpoints.courses,
        data: data,
      );
      if (response is Map<String, dynamic>) {
        final course = CourseModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
        _mockCourses.add(course);
        return course;
      }
    } catch (_) {
      // Local fallback
    }

    final newCourse = CourseModel(
      id: 'course-${DateTime.now().millisecondsSinceEpoch}',
      code: data['code']?.toString() ?? 'CS-NEW',
      name: data['name']?.toString() ?? 'مقرر دراسي جديد',
      nameEn: data['name_en']?.toString(),
      departmentId: data['department_id']?.toString() ?? 'dept-01',
      departmentName: data['department_name']?.toString() ?? 'علوم الحاسوب',
      creditHours: (data['credit_hours'] as num?)?.toInt() ?? 3,
      lectureHours: (data['lecture_hours'] as num?)?.toInt() ?? 2,
      labHours: (data['lab_hours'] as num?)?.toInt() ?? 2,
      level: (data['level'] as num?)?.toInt() ?? 1,
      isActive: data['is_active'] as bool? ?? true,
      description: data['description']?.toString(),
      createdAt: DateTime.now(),
    );
    _mockCourses.add(newCourse);
    return newCourse;
  }

  /// Updates an existing course
  Future<CourseModel> updateCourse(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '${ApiEndpoints.courses}/$id',
        data: data,
      );
      if (response is Map<String, dynamic>) {
        return CourseModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Local fallback
    }

    final index = _mockCourses.indexWhere((c) => c.id == id);
    if (index != -1) {
      final current = _mockCourses[index];
      final updated = current.copyWith(
        code: data['code']?.toString(),
        name: data['name']?.toString(),
        nameEn: data['name_en']?.toString(),
        departmentId: data['department_id']?.toString(),
        departmentName: data['department_name']?.toString(),
        creditHours: (data['credit_hours'] as num?)?.toInt(),
        lectureHours: (data['lecture_hours'] as num?)?.toInt(),
        labHours: (data['lab_hours'] as num?)?.toInt(),
        level: (data['level'] as num?)?.toInt(),
        isActive: data['is_active'] as bool?,
        description: data['description']?.toString(),
      );
      _mockCourses[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'المقرر الدراسي المطلوب غير موجود');
  }

  /// Deletes a course
  Future<bool> deleteCourse(String id) async {
    try {
      await _apiClient.delete('${ApiEndpoints.courses}/$id');
      _mockCourses.removeWhere((c) => c.id == id);
      return true;
    } catch (_) {
      _mockCourses.removeWhere((c) => c.id == id);
      return true;
    }
  }

  /// Toggles active status of a course
  Future<bool> toggleStatus(String id, bool isActive) async {
    try {
      await _apiClient.patch(
        '${ApiEndpoints.courses}/$id/status',
        data: {'is_active': isActive},
      );
    } catch (_) {
      // Fallback
    }

    final index = _mockCourses.indexWhere((c) => c.id == id);
    if (index != -1) {
      _mockCourses[index] = _mockCourses[index].copyWith(isActive: isActive);
      return true;
    }
    return false;
  }
}
