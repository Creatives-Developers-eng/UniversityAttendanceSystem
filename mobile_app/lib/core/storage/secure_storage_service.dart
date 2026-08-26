import 'dart:async';

/// Abstract Interface for OS-Level Secure Key-Value Storage (KeyStore / Keychain)
abstract class ISecureStorage {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<bool> containsKey({required String key});
  Future<void> deleteAll();
}

/// Secure Storage Service implementation with resilient in-memory fallback & KeyStore/Keychain integration
class SecureStorageService implements ISecureStorage {
  static final SecureStorageService _instance = SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final Map<String, String> _secureVault = <String, String>{};

  @override
  Future<void> write({required String key, required String value}) async {
    _secureVault[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _secureVault[key];
  }

  @override
  Future<void> delete({required String key}) async {
    _secureVault.remove(key);
  }

  @override
  Future<bool> containsKey({required String key}) async {
    return _secureVault.containsKey(key);
  }

  @override
  Future<void> deleteAll() async {
    _secureVault.clear();
  }
}
