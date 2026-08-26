import 'user_role.dart';
import 'device_state.dart';

/// Active User Session on the Local Mobile Device
class UserSession {
  final String userId;
  final String username;
  final String fullName;
  final UserRole role;
  final DeviceState deviceState;
  final String? deviceId;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? boundAt;

  const UserSession({
    required this.userId,
    required this.username,
    required this.fullName,
    required this.role,
    required this.deviceState,
    this.deviceId,
    this.accessToken,
    this.refreshToken,
    this.boundAt,
  });

  bool get isBound => deviceState == DeviceState.bound;

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'full_name': fullName,
      'role': role.code,
      'device_state': deviceState.value,
      'device_id': deviceId,
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'bound_at': boundAt?.toIso8601String(),
    };
  }

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      role: UserRole.fromCode(json['role'] as String? ?? 'STUDENT'),
      deviceState: DeviceState.fromString(json['device_state'] as String? ?? 'Unregistered'),
      deviceId: json['device_id'] as String?,
      accessToken: json['access_token'] as String?,
      refreshToken: json['refresh_token'] as String?,
      boundAt: json['bound_at'] != null ? DateTime.tryParse(json['bound_at'] as String) : null,
    );
  }

  UserSession copyWith({
    String? userId,
    String? username,
    String? fullName,
    UserRole? role,
    DeviceState? deviceState,
    String? deviceId,
    String? accessToken,
    String? refreshToken,
    DateTime? boundAt,
  }) {
    return UserSession(
      userId: userId ?? this.userId,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      deviceState: deviceState ?? this.deviceState,
      deviceId: deviceId ?? this.deviceId,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      boundAt: boundAt ?? this.boundAt,
    );
  }
}
