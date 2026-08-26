/// Model representing an Academic Department in the Faculty
class DepartmentModel {
  final String id;
  final String code;
  final String name;
  final String? nameEn;
  final String? description;
  final String? headOfDepartment;
  final int studentCount;
  final int teacherCount;
  final bool isActive;
  final DateTime? createdAt;

  const DepartmentModel({
    required this.id,
    required this.code,
    required this.name,
    this.nameEn,
    this.description,
    this.headOfDepartment,
    this.studentCount = 0,
    this.teacherCount = 0,
    this.isActive = true,
    this.createdAt,
  });

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameEn: json['name_en']?.toString(),
      description: json['description']?.toString(),
      headOfDepartment: json['head_of_department']?.toString(),
      studentCount: (json['student_count'] as num?)?.toInt() ?? 0,
      teacherCount: (json['teacher_count'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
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
      'description': description,
      'head_of_department': headOfDepartment,
      'student_count': studentCount,
      'teacher_count': teacherCount,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  DepartmentModel copyWith({
    String? id,
    String? code,
    String? name,
    String? nameEn,
    String? description,
    String? headOfDepartment,
    int? studentCount,
    int? teacherCount,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return DepartmentModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      nameEn: nameEn ?? this.nameEn,
      description: description ?? this.description,
      headOfDepartment: headOfDepartment ?? this.headOfDepartment,
      studentCount: studentCount ?? this.studentCount,
      teacherCount: teacherCount ?? this.teacherCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
