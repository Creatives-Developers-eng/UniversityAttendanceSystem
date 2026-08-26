import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/authentication/models/device_activation_dto.dart';
import 'package:mobile_app/authentication/models/device_state.dart';
import 'package:mobile_app/authentication/models/user_role.dart';
import 'package:mobile_app/authentication/models/user_session.dart';
import 'package:mobile_app/authentication/services/device_binding_service.dart';
import 'package:mobile_app/core/storage/app_storage.dart';
import 'package:mobile_app/core/storage/local_preferences_service.dart';
import 'package:mobile_app/core/storage/secure_storage_service.dart';
import 'package:mobile_app/core/storage/storage_keys.dart';

void main() {
  group('Task 03: Local & Secure Storage Layer Tests', () {
    late AppStorage appStorage;
    late SecureStorageService secureStorage;
    late LocalPreferencesService preferences;

    setUp(() async {
      appStorage = AppStorage();
      secureStorage = SecureStorageService();
      preferences = LocalPreferencesService();
      await appStorage.factoryReset();
    });

    test('StorageKeys Constants Integrity', () {
      expect(StorageKeys.accessToken, 'sec_jwt_access_token');
      expect(StorageKeys.refreshToken, 'sec_jwt_refresh_token');
      expect(StorageKeys.deviceIdentifier, 'sec_device_identifier');
      expect(StorageKeys.deviceFingerprint, 'sec_device_fingerprint');
      expect(StorageKeys.dbEncryptionKey, 'sec_sqlcipher_encryption_key');
      expect(StorageKeys.isActivated, 'pref_is_device_activated');
      expect(StorageKeys.deviceState, 'pref_device_state');
      expect(StorageKeys.userSessionJson, 'pref_user_session_json');
    });

    test('SecureStorageService CRUD operations', () async {
      expect(await secureStorage.read(key: 'secret_key'), null);

      await secureStorage.write(key: 'secret_key', value: 'encrypted_value_123');
      expect(await secureStorage.read(key: 'secret_key'), 'encrypted_value_123');
      expect(await secureStorage.containsKey(key: 'secret_key'), true);

      await secureStorage.delete(key: 'secret_key');
      expect(await secureStorage.read(key: 'secret_key'), null);
      expect(await secureStorage.containsKey(key: 'secret_key'), false);

      await secureStorage.write(key: 'k1', value: 'v1');
      await secureStorage.write(key: 'k2', value: 'v2');
      await secureStorage.deleteAll();
      expect(await secureStorage.read(key: 'k1'), null);
      expect(await secureStorage.read(key: 'k2'), null);
    });

    test('LocalPreferencesService types storage', () async {
      await preferences.setString('str_key', 'hello');
      await preferences.setBool('bool_key', true);
      await preferences.setInt('int_key', 42);

      expect(await preferences.getString('str_key'), 'hello');
      expect(await preferences.getBool('bool_key'), true);
      expect(await preferences.getInt('int_key'), 42);

      await preferences.remove('str_key');
      expect(await preferences.getString('str_key'), null);

      await preferences.clear();
      expect(await preferences.getBool('bool_key'), null);
      expect(await preferences.getInt('int_key'), null);
    });

    test('AppStorage Token Management', () async {
      await appStorage.saveTokens(
        accessToken: 'access_jwt_abc',
        refreshToken: 'refresh_jwt_xyz',
      );

      expect(await appStorage.getAccessToken(), 'access_jwt_abc');
      expect(await appStorage.getRefreshToken(), 'refresh_jwt_xyz');
    });

    test('AppStorage Device Credentials & Encryption Key', () async {
      await appStorage.saveDeviceCredentials(
        deviceIdentifier: 'PHONE-SN-999',
        deviceFingerprint: 'FP-SHA256-HEX',
      );

      expect(await appStorage.getDeviceIdentifier(), 'PHONE-SN-999');
      expect(await appStorage.getDeviceFingerprint(), 'FP-SHA256-HEX');

      await appStorage.saveDbEncryptionKey('AES256_DB_KEY_987654321');
      expect(await appStorage.getDbEncryptionKey(), 'AES256_DB_KEY_987654321');
    });

    test('AppStorage UserSession Persistence and Restoration', () async {
      expect(await appStorage.isDeviceActivated(), false);
      expect(await appStorage.getUserSession(), null);

      final session = UserSession(
        userId: 'usr-student-01',
        username: 's_ahmed',
        fullName: 'أحمد إبراهيم',
        role: UserRole.student,
        deviceState: DeviceState.bound,
        deviceId: 'dev-phone-1',
        accessToken: 'jwt_tok_1',
        refreshToken: 'jwt_ref_1',
        boundAt: DateTime.now(),
      );

      await appStorage.saveUserSession(session);

      expect(await appStorage.isDeviceActivated(), true);
      expect(await appStorage.getActiveUserRole(), UserRole.student);
      expect(await appStorage.getDeviceState(), DeviceState.bound);

      final restored = await appStorage.getUserSession();
      expect(restored != null, true);
      expect(restored?.userId, 'usr-student-01');
      expect(restored?.username, 's_ahmed');
      expect(restored?.fullName, 'أحمد إبراهيم');
      expect(restored?.role, UserRole.student);
      expect(restored?.deviceState, DeviceState.bound);
    });

    test('AppStorage Theme Settings', () async {
      expect(await appStorage.getThemeMode(), 'system');
      await appStorage.saveThemeMode('dark');
      expect(await appStorage.getThemeMode(), 'dark');
    });

    test('AppStorage Session Clear & Factory Reset', () async {
      const session = UserSession(
        userId: 'usr-1',
        username: 'u1',
        fullName: 'f1',
        role: UserRole.delegate,
        deviceState: DeviceState.bound,
        accessToken: 'tok',
        refreshToken: 'ref',
      );
      await appStorage.saveUserSession(session);
      expect(await appStorage.isDeviceActivated(), true);

      await appStorage.clearUserSession();
      expect(await appStorage.isDeviceActivated(), false);
      expect(await appStorage.getAccessToken(), null);
      expect(await appStorage.getUserSession(), null);

      await appStorage.saveTokens(accessToken: 't1', refreshToken: 't2');
      await appStorage.factoryReset();
      expect(await appStorage.getAccessToken(), null);
      expect(await appStorage.getThemeMode(), 'system');
    });

    test('DeviceBindingService integrates with AppStorage on activation', () async {
      final bindingService = DeviceBindingService();
      await bindingService.clearSession();

      final result = await bindingService.activateDevice(
        const DeviceActivationDto(
          code: 'ACT-DEL202',
          deviceIdentifier: 'PHONE-DEL-01',
          deviceFingerprint: 'FP-DEL-01',
        ),
      );

      expect(result.isSuccess, true);
      expect(result.session?.role, UserRole.delegate);

      // Verify that session was persisted in AppStorage
      final savedSession = await appStorage.getUserSession();
      expect(savedSession != null, true);
      expect(savedSession?.role, UserRole.delegate);
      expect(await appStorage.isDeviceActivated(), true);

      // Initialize service from cold start
      bindingService.setSession(null);
      expect(bindingService.isDeviceBound, false);

      final restored = await bindingService.initialize();
      expect(restored?.role, UserRole.delegate);
      expect(bindingService.isDeviceBound, true);
    });
  });
}
