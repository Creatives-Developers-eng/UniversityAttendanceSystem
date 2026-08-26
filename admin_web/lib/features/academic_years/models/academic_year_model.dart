/// Model representing an Academic Year in the University System
class AcademicYearModel {
  final String id;
  final String name;
  final String code;
  final DateTime startDate;
  final DateTime endDate;
  final bool isCurrent;
  final bool isActive;
  final int semestersCount;
  final DateTime? createdAt;

  const AcademicYearModel({
    required this.id,
    required this.name,
    required this.code,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
    this.isActive = true,
    this.semestersCount = 2,
    this.createdAt,
  });

  factory AcademicYearModel.fromJson(Map<String, dynamic> json) {
    return AcademicYearModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'].toString())
          : DateTime(2025, 9, 1),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'].toString())
          : DateTime(2026, 6, 30),
      isCurrent: json['is_current'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      semestersCount: (json['semesters_count'] as num?)?.toInt() ?? 2,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'is_current': isCurrent,
      'is_active': isActive,
      'semesters_count': semestersCount,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  AcademicYearModel copyWith({
    String? id,
    String? name,
    String? code,
    DateTime? startDate,
    DateTime? endDate,
    bool? isCurrent,
    bool? isActive,
    int? semestersCount,
    DateTime? createdAt,
  }) {
    return AcademicYearModel(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
      isActive: isActive ?? this.isActive,
      semestersCount: semestersCount ?? this.semestersCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
