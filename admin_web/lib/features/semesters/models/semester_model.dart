/// Model representing an Academic Semester
class SemesterModel {
  final String id;
  final String academicYearId;
  final String academicYearName;
  final String code;
  final String name;
  final int termNumber; // 1: Fall/First, 2: Spring/Second, 3: Summer
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;
  final bool isActive;
  final int totalCourses;
  final DateTime? createdAt;

  const SemesterModel({
    required this.id,
    required this.academicYearId,
    required this.academicYearName,
    required this.code,
    required this.name,
    this.termNumber = 1,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
    this.isActive = true,
    this.totalCourses = 0,
    this.createdAt,
  });

  factory SemesterModel.fromJson(Map<String, dynamic> json) {
    return SemesterModel(
      id: json['id']?.toString() ?? '',
      academicYearId: json['academic_year_id']?.toString() ?? 'year-2025-2026',
      academicYearName: json['academic_year_name']?.toString() ?? 'العام الجامعي 2025-2026',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      termNumber: (json['term_number'] as num?)?.toInt() ?? 1,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'].toString())
          : DateTime(2025, 9, 1),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'].toString())
          : DateTime(2026, 1, 30),
      isCurrent: json['is_current'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      totalCourses: (json['total_courses'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'academic_year_id': academicYearId,
      'academic_year_name': academicYearName,
      'code': code,
      'name': name,
      'term_number': termNumber,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'is_current': isCurrent,
      'is_active': isActive,
      'total_courses': totalCourses,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  SemesterModel copyWith({
    String? id,
    String? academicYearId,
    String? academicYearName,
    String? code,
    String? name,
    int? termNumber,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    bool? isActive,
    int? totalCourses,
    DateTime? createdAt,
  }) {
    return SemesterModel(
      id: id ?? this.id,
      academicYearId: academicYearId ?? this.academicYearId,
      academicYearName: academicYearName ?? this.academicYearName,
      code: code ?? this.code,
      name: name ?? this.name,
      termNumber: termNumber ?? this.termNumber,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      isActive: isActive ?? this.isActive,
      totalCourses: totalCourses ?? this.totalCourses,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
