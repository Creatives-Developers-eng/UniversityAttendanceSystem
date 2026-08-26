import 'dart:convert';
import 'secure_storage_service.dart';
import 'local_preferences_service.dart';
import 'storage_keys.dart';
import '../../authentication/models/user_session.dart';
import '../../authentication/models/user_role.dart';
import '../../authentication/models/device_state.dart';

/// Unified Application Storage Facade
/// Manages both OS-level encrypted credentials and standard local settings
class AppStorage {
  static final AppStorage _instance = AppStorage._internal();
  factory AppStorage() => _instance;
  AppStorage._internal();

  final ISecureStorage _secureStorage = SecureStorageService();
  final ILocalPreferences _preferences = LocalPreferencesService();

  ISecureStorage get secureStorage => _secureStorage;
  ILocalPreferences get preferences => _preferences;

  // ==========================================
  // 1. Authentication & Security Credentials
  // ==========================================

  /// Save JWT Access and Refresh Tokens securely
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _secureStorage.write(key: StorageKeys.accessToken, value: accessToken);
    await _secureStorage.write(key: StorageKeys.refreshToken, value: refreshToken);
  }

  /// Retrieve the encrypted JWT Access Token
  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: StorageKeys.accessToken);
  }

  /// Retrieve the encrypted JWT Refresh Token
  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: StorageKeys.refreshToken);
  }

  /// Save unique device identifier and hardware fingerprint
  Future<void> saveDeviceCredentials({
    required String deviceIdentifier,
    required String deviceFingerprint,
  }) async {
    await _secureStorage.write(key: StorageKeys.deviceIdentifier, value: deviceIdentifier);
    await _secureStorage.write(key: StorageKeys.deviceFingerprint, value: deviceFingerprint);
  }

  /// Get device identifier
  Future<String?> getDeviceIdentifier() async {
    return _secureStorage.read(key: StorageKeys.deviceIdentifier);
  }

  /// Get device fingerprint
  Future<String?> getDeviceFingerprint() async {
    return _secureStorage.read(key: StorageKeys.deviceFingerprint);
  }

  /// Save SQLCipher local database encryption key in OS KeyStore/Keychain
  Future<void> saveDbEncryptionKey(String encryptionKey) async {
    await _secureStorage.write(key: StorageKeys.dbEncryptionKey, value: encryptionKey);
  }

  /// Retrieve the SQLCipher local database encryption key
  Future<String?> getDbEncryptionKey() async {
    return _secureStorage.read(key: StorageKeys.dbEncryptionKey);
  }

  // ==========================================
  // 2. User Session & Device State
  // ==========================================

  /// Save the full UserSession object locally
  Future<void> saveUserSession(UserSession session) async {
    final sessionMap = session.toJson();
    final jsonString = jsonEncode(sessionMap);

    await _preferences.setString(StorageKeys.userSessionJson, jsonString);
    await _preferences.setString(StorageKeys.activeUserRole, session.role.code);
    await _preferences.setString(StorageKeys.activeUserId, session.userId);
    await _preferences.setString(StorageKeys.activeUsername, session.username);
    await _preferences.setString(StorageKeys.activeFullName, session.fullName);
    await _preferences.setString(StorageKeys.deviceState, session.deviceState.value);
    await _preferences.setBool(StorageKeys.isActivated, session.isBound);

    if (session.accessToken != null && session.refreshToken != null) {
      await saveTokens(
        accessToken: session.accessToken!,
        refreshToken: session.refreshToken!,
      );
    }
  }

  /// Retrieve the active UserSession from local storage
  Future<UserSession?> getUserSession() async {
    final jsonString = await _preferences.getString(StorageKeys.userSessionJson);
    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }

    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserSession.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  /// Check if the device is activated and bound
  Future<bool> isDeviceActivated() async {
    final flag = await _preferences.getBool(StorageKeys.isActivated);
    if (flag != null && flag) return true;

    final session = await getUserSession();
    return session?.isBound ?? false;
  }

  /// Retrieve the active user role
  Future<UserRole?> getActiveUserRole() async {
    final roleCode = await _preferences.getString(StorageKeys.activeUserRole);
    if (roleCode == null) return null;
    return UserRole.fromCode(roleCode);
  }

  /// Retrieve device binding state
  Future<DeviceState> getDeviceState() async {
    final stateString = await _preferences.getString(StorageKeys.deviceState);
    if (stateString == null) return DeviceState.unregistered;
    return DeviceState.fromString(stateString);
  }

  // ==========================================
  // 3. App Settings & Theme
  // ==========================================

  /// Save user theme mode preference ('light', 'dark', 'system')
  Future<void> saveThemeMode(String mode) async {
    await _preferences.setString(StorageKeys.themeMode, mode);
  }

  /// Get user theme mode preference
  Future<String> getThemeMode() async {
    final mode = await _preferences.getString(StorageKeys.themeMode);
    return mode ?? 'system';
  }

  // ==========================================
  // 4. Session Clear & Factory Reset
  // ==========================================

  /// Clear active user session (Logout)
  Future<void> clearUserSession() async {
    await _secureStorage.delete(key: StorageKeys.accessToken);
    await _secureStorage.delete(key: StorageKeys.refreshToken);
    await _secureStorage.delete(key: StorageKeys.sessionToken);

    await _preferences.remove(StorageKeys.userSessionJson);
    await _preferences.remove(StorageKeys.activeUserRole);
    await _preferences.remove(StorageKeys.activeUserId);
    await _preferences.remove(StorageKeys.activeUsername);
    await _preferences.remove(StorageKeys.activeFullName);
    await _preferences.setBool(StorageKeys.isActivated, false);
    await _preferences.setString(StorageKeys.deviceState, DeviceState.unregistered.value);
  }

  /// Factory Reset: Erase all secure storage and local preferences
  Future<void> factoryReset() async {
    await _secureStorage.deleteAll();
    await _preferences.clear();
  }
}
