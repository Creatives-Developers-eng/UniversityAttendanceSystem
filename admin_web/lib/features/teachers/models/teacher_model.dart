/// Academic Teaching Staff Type (Theoretical / Practical / Both)
enum TeacherType {
  theoretical,
  practical,
  both,
}

/// Model representing a University Faculty Member / Teaching Staff
class TeacherModel {
  final String id;
  final String teacherNumber;
  final String fullName;
  final String email;
  final String phone;
  final String departmentId;
  final String departmentName;
  final String academicTitle; // أستاذ دكتور, أستاذ مشارك, أستاذ مساعد, محاضر, معيد
  final String teacherType; // 'THEORETICAL', 'PRACTICAL', 'BOTH'
  final int assignedSectionsCount;
  final bool isActive;
  final DateTime? createdAt;

  const TeacherModel({
    required this.id,
    required this.teacherNumber,
    required this.fullName,
    required this.email,
    this.phone = '',
    required this.departmentId,
    required this.departmentName,
    this.academicTitle = 'أستاذ مساعد',
    this.teacherType = 'THEORETICAL',
    this.assignedSectionsCount = 0,
    this.isActive = true,
    this.createdAt,
  });

  bool get isTheoretical => teacherType == 'THEORETICAL' || teacherType == 'BOTH';
  bool get isPractical => teacherType == 'PRACTICAL' || teacherType == 'BOTH';
  bool get isBoth => teacherType == 'BOTH';

  String get teacherTypeArabic {
    switch (teacherType.toUpperCase()) {
      case 'THEORETICAL':
        return 'نظري';
      case 'PRACTICAL':
        return 'عملي';
      case 'BOTH':
        return 'نظري وعملي';
      default:
        return teacherType;
    }
  }

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    return TeacherModel(
      id: json['id']?.toString() ?? '',
      teacherNumber: json['teacher_number']?.toString() ?? json['employee_number']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      departmentId: json['department_id']?.toString() ?? 'dept-01',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      academicTitle: json['academic_title']?.toString() ?? 'أستاذ مساعد',
      teacherType: json['teacher_type']?.toString().toUpperCase() ?? 'THEORETICAL',
      assignedSectionsCount: (json['assigned_sections_count'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_number': teacherNumber,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department_id': departmentId,
      'department_name': departmentName,
      'academic_title': academicTitle,
      'teacher_type': teacherType,
      'assigned_sections_count': assignedSectionsCount,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  TeacherModel copyWith({
    String? id,
    String? teacherNumber,
    String? fullName,
    String? email,
    String? phone,
    String? departmentId,
    String? departmentName,
    String? academicTitle,
    String? teacherType,
    int? assignedSectionsCount,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return TeacherModel(
      id: id ?? this.id,
      teacherNumber: teacherNumber ?? this.teacherNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      academicTitle: academicTitle ?? this.academicTitle,
      teacherType: teacherType ?? this.teacherType,
      assignedSectionsCount: assignedSectionsCount ?? this.assignedSectionsCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
