import 'dart:async';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_error.dart';
import '../../core/storage/app_storage.dart';
import '../models/device_state.dart';
import '../models/user_role.dart';
import '../models/user_session.dart';
import '../models/device_activation_dto.dart';

/// Result wrapper for Device Binding operations
class BindingResult {
  final bool isSuccess;
  final UserSession? session;
  final String? errorMessage;

  const BindingResult.success(this.session)
      : isSuccess = true,
        errorMessage = null;

  const BindingResult.failure(this.errorMessage)
      : isSuccess = false,
        session = null;
}

/// Service managing Device Binding, Activation, and Authentication Lifecycle
class DeviceBindingService {
  static final DeviceBindingService _instance = DeviceBindingService._internal();
  factory DeviceBindingService({ApiClient? apiClient, AppStorage? storage}) {
    if (apiClient != null) _instance._apiClient = apiClient;
    if (storage != null) _instance._storage = storage;
    return _instance;
  }

  DeviceBindingService._internal()
      : _apiClient = ApiClient(),
        _storage = AppStorage();

  ApiClient _apiClient;
  AppStorage _storage;
  UserSession? _currentSession;

  /// Get the active session on this device
  UserSession? get currentSession => _currentSession;

  /// Check if the device is currently bound to a valid user account
  bool get isDeviceBound => _currentSession?.isBound ?? false;

  /// Initialize and restore stored session from local secure storage
  Future<UserSession?> initialize() async {
    _currentSession = await _storage.getUserSession();
    return _currentSession;
  }

  /// Set the active session directly (used for initialization or tests)
  void setSession(UserSession? session) {
    _currentSession = session;
  }

  /// Activate and bind the device using a real activation code against PostgreSQL / NestJS
  Future<BindingResult> activateDevice(DeviceActivationDto dto) async {
    final cleanCode = dto.code.trim().toUpperCase();

    if (cleanCode.isEmpty) {
      return const BindingResult.failure('يرجى إدخال رمز التفعيل الأكاديمي');
    }

    if (cleanCode.length < 6) {
      return const BindingResult.failure('رمز التفعيل غير صالح (أقل من 6 خانات)');
    }

    try {
      final response = await _apiClient.post<dynamic>(
        ApiEndpoints.deviceBind,
        body: dto.toJson(),
      );

      if (response.isSuccess && response.data is Map) {
        final resMap = response.data as Map<String, dynamic>;
        final data = resMap['data'] as Map<String, dynamic>? ?? resMap;

        // Parse Role dynamically from Backend PostgreSQL
        final roleStr = data['role']?.toString() ?? 'STUDENT';
        final isDelegate = data['is_delegate'] == true;
        final teacherType = data['teacher_type']?.toString();

        UserRole assignedRole;
        if (roleStr == 'ADMIN') {
          assignedRole = UserRole.admin;
        } else if (roleStr == 'TEACHER') {
          if (teacherType == 'PRACTICAL_TEACHER') {
            assignedRole = UserRole.practicalTeacher;
          } else {
            assignedRole = UserRole.theoreticalTeacher;
          }
        } else if (isDelegate) {
          assignedRole = UserRole.delegate;
        } else {
          assignedRole = UserRole.student;
        }

        final newSession = UserSession(
          userId: data['user_id']?.toString() ?? 'usr-${DateTime.now().millisecondsSinceEpoch}',
          username: data['username']?.toString() ?? 'user',
          fullName: data['full_name']?.toString() ?? 'المستخدم الأكاديمي',
          role: assignedRole,
          deviceState: DeviceState.bound,
          deviceId: data['device_id']?.toString() ?? dto.deviceIdentifier,
          accessToken: data['access_token']?.toString() ?? '',
          refreshToken: data['refresh_token']?.toString() ?? '',
          boundAt: DateTime.now(),
        );

        _currentSession = newSession;
        await _storage.saveUserSession(newSession);

        return BindingResult.success(newSession);
      } else {
        return const BindingResult.failure('فشل التحقق من رمز التفعيل الأكاديمي');
      }
    } on ApiException catch (e) {
      return BindingResult.failure(e.message);
    } catch (e) {
      return BindingResult.failure(
        'تعذر الاتصال بخادم العمادة (${_apiClient.baseUrl}). يرجى التأكد من تشغيل الخادم الخلفي والاتصال بالشبكة.',
      );
    }
  }

  /// Revoke and unbind this device
  Future<void> revokeDevice() async {
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        deviceState: DeviceState.revoked,
      );
      await _storage.saveUserSession(_currentSession!);
    }
  }

  /// Clear the local session (Factory Reset / Logout)
  Future<void> clearSession() async {
    _currentSession = null;
    await _storage.clearUserSession();
  }
}
