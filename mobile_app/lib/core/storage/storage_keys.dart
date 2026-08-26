/// Centralized Storage Keys for Secure and Local Key-Value Persistence
abstract class StorageKeys {
  // Secure Storage Keys (Encrypted by KeyStore / Keychain)
  static const String accessToken = 'sec_jwt_access_token';
  static const String refreshToken = 'sec_jwt_refresh_token';
  static const String deviceIdentifier = 'sec_device_identifier';
  static const String deviceFingerprint = 'sec_device_fingerprint';
  static const String dbEncryptionKey = 'sec_sqlcipher_encryption_key';
  static const String sessionToken = 'sec_active_session_token';

  // Standard Local Preferences Keys
  static const String isActivated = 'pref_is_device_activated';
  static const String deviceState = 'pref_device_state';
  static const String userSessionJson = 'pref_user_session_json';
  static const String activeUserRole = 'pref_active_user_role';
  static const String activeUserId = 'pref_active_user_id';
  static const String activeUsername = 'pref_active_username';
  static const String activeFullName = 'pref_active_full_name';
  static const String lastSyncTimestamp = 'pref_last_sync_timestamp';
  static const String themeMode = 'pref_app_theme_mode';
  static const String appLanguage = 'pref_app_language';
}
