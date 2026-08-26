/// Model representing a University Student
class StudentModel {
  final String id;
  final String studentNumber;
  final String fullName;
  final String email;
  final String phone;
  final String departmentId;
  final String departmentName;
  final int level;
  final bool hasBiometricTemplate;
  final bool hasBoundDevice;
  final String? boundDeviceId;
  final String? boundDeviceName;
  final bool isActive;
  final DateTime? createdAt;

  const StudentModel({
    required this.id,
    required this.studentNumber,
    required this.fullName,
    required this.email,
    this.phone = '',
    required this.departmentId,
    required this.departmentName,
    this.level = 1,
    this.hasBiometricTemplate = false,
    this.hasBoundDevice = false,
    this.boundDeviceId,
    this.boundDeviceName,
    this.isActive = true,
    this.createdAt,
  });

  String get levelArabic => 'المستوى $level';

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id']?.toString() ?? '',
      studentNumber: json['student_number']?.toString() ?? json['studentNumber']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      departmentId: json['department_id']?.toString() ?? 'dept-01',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      level: (json['level'] as num?)?.toInt() ?? 1,
      hasBiometricTemplate: json['has_biometric_template'] as bool? ?? json['hasBiometrics'] as bool? ?? false,
      hasBoundDevice: json['has_bound_device'] as bool? ?? json['hasDevice'] as bool? ?? false,
      boundDeviceId: json['bound_device_id']?.toString(),
      boundDeviceName: json['bound_device_name']?.toString(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_number': studentNumber,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'department_id': departmentId,
      'department_name': departmentName,
      'level': level,
      'has_biometric_template': hasBiometricTemplate,
      'has_bound_device': hasBoundDevice,
      'bound_device_id': boundDeviceId,
      'bound_device_name': boundDeviceName,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  StudentModel copyWith({
    String? id,
    String? studentNumber,
    String? fullName,
    String? email,
    String? phone,
    String? departmentId,
    String? departmentName,
    int? level,
    bool? hasBiometricTemplate,
    bool? hasBoundDevice,
    String? boundDeviceId,
    String? boundDeviceName,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return StudentModel(
      id: id ?? this.id,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      departmentId: departmentId ?? this.departmentId,
      departmentName: departmentName ?? this.departmentName,
      level: level ?? this.level,
      hasBiometricTemplate: hasBiometricTemplate ?? this.hasBiometricTemplate,
      hasBoundDevice: hasBoundDevice ?? this.hasBoundDevice,
      boundDeviceId: boundDeviceId ?? this.boundDeviceId,
      boundDeviceName: boundDeviceName ?? this.boundDeviceName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
