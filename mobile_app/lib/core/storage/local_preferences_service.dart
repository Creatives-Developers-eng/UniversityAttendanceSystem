import 'dart:async';

/// Abstract Interface for standard non-sensitive local preferences
abstract class ILocalPreferences {
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);
  Future<void> setInt(String key, int value);
  Future<int?> getInt(String key);
  Future<void> remove(String key);
  Future<void> clear();
}

/// Local Preferences Service for general app settings and flags
class LocalPreferencesService implements ILocalPreferences {
  static final LocalPreferencesService _instance = LocalPreferencesService._internal();
  factory LocalPreferencesService() => _instance;
  LocalPreferencesService._internal();

  final Map<String, Object> _store = <String, Object>{};

  @override
  Future<void> setString(String key, String value) async {
    _store[key] = value;
  }

  @override
  Future<String?> getString(String key) async {
    return _store[key] as String?;
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _store[key] = value;
  }

  @override
  Future<bool?> getBool(String key) async {
    return _store[key] as bool?;
  }

  @override
  Future<void> setInt(String key, int value) async {
    _store[key] = value;
  }

  @override
  Future<int?> getInt(String key) async {
    return _store[key] as int?;
  }

  @override
  Future<void> remove(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clear() async {
    _store.clear();
  }
}
