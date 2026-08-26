import '../../../../core/api/web_api_client.dart';
import '../../../../core/api/api_endpoints.dart';
import '../models/student_image_model.dart';

/// StudentImagesService: REST API Service for Student Reference Images & Biometric Compliance
class StudentImagesService {
  final WebApiClient _apiClient;
  final List<StudentImageModel> _mockImages = [
    StudentImageModel(
      studentId: 'std-1',
      studentNumber: '44101001',
      fullName: 'أحمد محمد العولقي',
      departmentName: 'علوم الحاسوب',
      imageUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
      qualityScore: 0.94,
      hasFaceDetected: true,
      hasMultipleFaces: false,
      isLightingAdequate: true,
      isCentered: true,
      status: ImageStatus.enrolled,
      enrolledAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    StudentImageModel(
      studentId: 'std-2',
      studentNumber: '44101002',
      fullName: 'بلال خالد الشامي',
      departmentName: 'علوم الحاسوب',
      imageUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=150',
      qualityScore: 0.88,
      hasFaceDetected: true,
      hasMultipleFaces: false,
      isLightingAdequate: true,
      isCentered: true,
      status: ImageStatus.enrolled,
      enrolledAt: DateTime.now().subtract(const Duration(days: 12)),
    ),
    const StudentImageModel(
      studentId: 'std-3',
      studentNumber: '44101003',
      fullName: 'جمال ناصر الريمي',
      departmentName: 'نظم المعلومات',
      imageUrl: null,
      qualityScore: 0.0,
      hasFaceDetected: false,
      hasMultipleFaces: false,
      isLightingAdequate: false,
      isCentered: false,
      status: ImageStatus.missing,
    ),
    StudentImageModel(
      studentId: 'std-4',
      studentNumber: '44101004',
      fullName: 'حسين طارق اليافعي',
      departmentName: 'هندسة البرمجيات',
      imageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      qualityScore: 0.55,
      hasFaceDetected: true,
      hasMultipleFaces: true, // Multiple faces detected
      isLightingAdequate: false,
      isCentered: false,
      status: ImageStatus.rejected,
      enrolledAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    const StudentImageModel(
      studentId: 'std-5',
      studentNumber: '44101005',
      fullName: 'رامي عادل الحداد',
      departmentName: 'علوم الحاسوب',
      imageUrl: null,
      qualityScore: 0.0,
      status: ImageStatus.missing,
    ),
  ];

  StudentImagesService({WebApiClient? apiClient})
      : _apiClient = apiClient ?? WebApiClient();

  /// Retrieves student images gallery with filters
  Future<List<StudentImageModel>> getStudentImages({
    String? searchQuery,
    ImageStatus? statusFilter,
    String? departmentName,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (statusFilter != null) queryParams['status'] = statusFilter.name;

      final response = await _apiClient.get(
        '${ApiEndpoints.students}/biometrics/images',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      if (response is List) {
        return response
            .map((e) => StudentImageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((e) => StudentImageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Local fallback
    }

    var list = List<StudentImageModel>.from(_mockImages);
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      final q = searchQuery.trim().toLowerCase();
      list = list
          .where((s) =>
              s.fullName.toLowerCase().contains(q) ||
              s.studentNumber.toLowerCase().contains(q))
          .toList();
    }
    if (statusFilter != null) {
      list = list.where((s) => s.status == statusFilter).toList();
    }
    if (departmentName != null && departmentName.isNotEmpty) {
      list = list.where((s) => s.departmentName == departmentName).toList();
    }
    return list;
  }

  /// Uploads and enrolls a new biometric reference image for a student
  Future<StudentImageModel> uploadReferenceImage({
    required String studentId,
    required String imageBase64OrUrl,
    double qualityScore = 0.92,
  }) async {
    try {
      final response = await _apiClient.post(
        '${ApiEndpoints.students}/$studentId/biometrics/image',
        data: {
          'image': imageBase64OrUrl,
          'quality_score': qualityScore,
        },
      );
      if (response is Map<String, dynamic>) {
        return StudentImageModel.fromJson(
            (response['data'] as Map<String, dynamic>?) ?? response);
      }
    } catch (_) {
      // Fallback
    }

    final index = _mockImages.indexWhere((s) => s.studentId == studentId);
    if (index != -1) {
      final updated = _mockImages[index].copyWith(
        imageUrl: imageBase64OrUrl,
        qualityScore: qualityScore,
        hasFaceDetected: true,
        hasMultipleFaces: false,
        isLightingAdequate: true,
        isCentered: true,
        status: qualityScore >= 0.75 ? ImageStatus.enrolled : ImageStatus.rejected,
        enrolledAt: DateTime.now(),
      );
      _mockImages[index] = updated;
      return updated;
    }
    throw const ApiException(message: 'الطالب غير موجود');
  }

  /// Deletes or resets a student's reference image
  Future<bool> deleteReferenceImage(String studentId) async {
    try {
      await _apiClient.delete('${ApiEndpoints.students}/$studentId/biometrics/image');
    } catch (_) {
      // Fallback
    }

    final index = _mockImages.indexWhere((s) => s.studentId == studentId);
    if (index != -1) {
      _mockImages[index] = _mockImages[index].copyWith(
        imageUrl: null,
        qualityScore: 0.0,
        hasFaceDetected: false,
        hasMultipleFaces: false,
        isLightingAdequate: false,
        isCentered: false,
        status: ImageStatus.missing,
      );
      return true;
    }
    return false;
  }
}
