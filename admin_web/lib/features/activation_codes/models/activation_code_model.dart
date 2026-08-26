/// Status enum for device activation codes
enum CodeStatus {
  active,
  used,
  expired,
  revoked,
}

/// Model representing a Single Device Binding & Activation Code
class ActivationCodeModel {
  final String id;
  final String code;
  final String targetRole; // 'STUDENT', 'DELEGATE', 'TEACHER'
  final String? targetUserId;
  final String targetUserName;
  final String targetUserNumber;
  final String departmentName;
  final CodeStatus status;
  final String? boundDeviceId;
  final String? boundDeviceModel;
  final DateTime expiresAt;
  final DateTime? usedAt;
  final DateTime createdAt;

  const ActivationCodeModel({
    required this.id,
    required this.code,
    required this.targetRole,
    this.targetUserId,
    required this.targetUserName,
    required this.targetUserNumber,
    this.departmentName = 'علوم الحاسوب',
    this.status = CodeStatus.active,
    this.boundDeviceId,
    this.boundDeviceModel,
    required this.expiresAt,
    this.usedAt,
    required this.createdAt,
  });

  bool get isUsable => status == CodeStatus.active && DateTime.now().isBefore(expiresAt);
  bool get isUsed => status == CodeStatus.used;
  bool get isExpired => status == CodeStatus.expired || (status == CodeStatus.active && DateTime.now().isAfter(expiresAt));
  bool get isRevoked => status == CodeStatus.revoked;

  String get statusArabic {
    if (isRevoked) return 'ملغي';
    if (isUsed) return 'تم التفعيل';
    if (isExpired) return 'منتهي الصلاحية';
    return 'متاح للتفعيل';
  }

  String get targetRoleArabic {
    switch (targetRole.toUpperCase()) {
      case 'STUDENT':
        return 'طالب';
      case 'DELEGATE':
        return 'مندوب';
      case 'TEACHER':
        return 'أستاذ';
      default:
        return targetRole;
    }
  }

  factory ActivationCodeModel.fromJson(Map<String, dynamic> json) {
    CodeStatus parseStatus(String? raw) {
      switch (raw?.toUpperCase()) {
        case 'USED':
          return CodeStatus.used;
        case 'EXPIRED':
          return CodeStatus.expired;
        case 'REVOKED':
          return CodeStatus.revoked;
        case 'ACTIVE':
        default:
          return CodeStatus.active;
      }
    }

    return ActivationCodeModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      targetRole: json['target_role']?.toString().toUpperCase() ?? 'STUDENT',
      targetUserId: json['target_user_id']?.toString(),
      targetUserName: json['target_user_name']?.toString() ?? '',
      targetUserNumber: json['target_user_number']?.toString() ?? '',
      departmentName: json['department_name']?.toString() ?? 'علوم الحاسوب',
      status: parseStatus(json['status']?.toString()),
      boundDeviceId: json['bound_device_id']?.toString(),
      boundDeviceModel: json['bound_device_model']?.toString(),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString()) ?? DateTime.now().add(const Duration(days: 7))
          : DateTime.now().add(const Duration(days: 7)),
      usedAt: json['used_at'] != null
          ? DateTime.tryParse(json['used_at'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'target_role': targetRole,
      'target_user_id': targetUserId,
      'target_user_name': targetUserName,
      'target_user_number': targetUserNumber,
      'department_name': departmentName,
      'status': status.name.toUpperCase(),
      'bound_device_id': boundDeviceId,
      'bound_device_model': boundDeviceModel,
      'expires_at': expiresAt.toIso8601String(),
      'used_at': usedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  ActivationCodeModel copyWith({
    String? id,
    String? code,
    String? targetRole,
    String? targetUserId,
    String? targetUserName,
    String? targetUserNumber,
    String? departmentName,
    CodeStatus? status,
    String? boundDeviceId,
    String? boundDeviceModel,
    DateTime? expiresAt,
    DateTime? usedAt,
    DateTime? createdAt,
  }) {
    return ActivationCodeModel(
      id: id ?? this.id,
      code: code ?? this.code,
      targetRole: targetRole ?? this.targetRole,
      targetUserId: targetUserId ?? this.targetUserId,
      targetUserName: targetUserName ?? this.targetUserName,
      targetUserNumber: targetUserNumber ?? this.targetUserNumber,
      departmentName: departmentName ?? this.departmentName,
      status: status ?? this.status,
      boundDeviceId: boundDeviceId ?? this.boundDeviceId,
      boundDeviceModel: boundDeviceModel ?? this.boundDeviceModel,
      expiresAt: expiresAt ?? this.expiresAt,
      usedAt: usedAt ?? this.usedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
