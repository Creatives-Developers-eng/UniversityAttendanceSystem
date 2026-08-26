/// Model representing an Academic Course in the Faculty
class CourseModel {
  final String id;
  final String code;
  final String name;
  final String? nameEn;
  final String departmentId;
  final String departmentName;
  final int creditHours;
  final int lectureHours;
  final int labHours;
  final int level; // 1 to 5
  final bool isActive;
  final String? description;
  final DateTime? createdAt;

  const CourseModel({
    required this.id,
    required this.code,
    required this.name,
    this.nameEn,
    required this.departmentId,
    required this.departmentName,
    this.creditHours = 3,
    this.lectureHours = 2,
    this.labHours = 2,
    this.level = 1,
    this.isActive = true,
    this.description,
    this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameEn: json['name_en']?.toString(),
      departmentId: json['department_id']?.toString() ?? 'dept-01',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      creditHours: (json['credit_hours'] as num?)?.toInt() ?? 3,
      lectureHours: (json['lecture_hours'] as num?)?.toInt() ?? 2,
      labHours: (json['lab_hours'] as num?)?.toInt() ?? 2,
      level: (json['level'] as num?)?.toInt() ?? 1,
      isActive: json['is_active'] as bool? ?? true,
      description: json['description']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'name_en': nameEn,
      'department_id': departmentId,
      'department_name': departmentName,
      'credit_hours': creditHours,
      'lecture_hours': lectureHours,
      'lab_hours': labHours,
      'level': level,
      'is_active': isActive,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  CourseModel copyWith({
    String? id,
    String? code,
    String? name,
    String? nameEn,
    String? departmentId,
    String? departmentName,
    int? creditHours,
    int? lectureHours,
    int? labHours,
    int? level,
    bool? isActive,
    String? description,
    DateTime? createdAt,
  }) {
    return CourseModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      creditHours: creditHours ?? this.creditHours,
      lectureHours: lectureHours ?? this.lectureHours,
      labHours: labHours ?? this.labHours,
      level: level ?? this.level,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
