/// Model representing an Academic Course Section (Theoretical / Practical)
class SectionModel {
  final String id;
  final String code;
  final String name;
  final String courseId;
  final String courseName;
  final String sectionType; // 'THEORY' or 'PRACTICAL'
  final int capacity;
  final int enrolledCount;
  final String? classroom;
  final String? scheduleDay;
  final String? scheduleTime;
  final bool isActive;
  final DateTime? createdAt;

  const SectionModel({
    required this.id,
    required this.code,
    required this.name,
    required this.courseId,
    required this.courseName,
    this.sectionType = 'THEORY',
    this.capacity = 50,
    this.enrolledCount = 0,
    this.classroom,
    this.scheduleDay,
    this.scheduleTime,
    this.isActive = true,
    this.createdAt,
  });

  bool get isTheory => sectionType == 'THEORY';
  bool get isPractical => sectionType == 'PRACTICAL';
  double get occupancyRate => capacity > 0 ? (enrolledCount / capacity).clamp(0.0, 1.0) : 0.0;

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      courseId: json['course_id']?.toString() ?? 'course-cs-101',
      courseName: json['course_name']?.toString() ?? 'مقدمة في البرمجة المتقدمة',
      sectionType: json['section_type']?.toString().toUpperCase() ?? 'THEORY',
      capacity: (json['capacity'] as num?)?.toInt() ?? 50,
      enrolledCount: (json['enrolled_count'] as num?)?.toInt() ?? 0,
      classroom: json['classroom']?.toString(),
      scheduleDay: json['schedule_day']?.toString(),
      scheduleTime: json['schedule_time']?.toString(),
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
      'course_id': courseId,
      'course_name': courseName,
      'section_type': sectionType,
      'capacity': capacity,
      'enrolled_count': enrolledCount,
      'classroom': classroom,
      'schedule_day': scheduleDay,
      'schedule_time': scheduleTime,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  SectionModel copyWith({
    String? id,
    String? code,
    String? name,
    String? courseId,
    String? courseName,
    String? sectionType,
    int? capacity,
    int? enrolledCount,
    String? classroom,
    String? scheduleDay,
    String? scheduleTime,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SectionModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      sectionType: sectionType ?? this.sectionType,
      capacity: capacity ?? this.capacity,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      classroom: classroom ?? this.classroom,
      scheduleDay: scheduleDay ?? this.scheduleDay,
      scheduleTime: scheduleTime ?? this.scheduleTime,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
