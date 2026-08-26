import 'dart:async';
import 'cache_policy.dart';
import 'connectivity_service.dart';

/// Represents a cached data item with timestamp and TTL
class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;
  final Duration ttl;

  const CacheEntry({
    required this.data,
    required this.cachedAt,
    this.ttl = const Duration(hours: 12),
  });

  bool get isExpired => DateTime.now().difference(cachedAt) > ttl;
}

/// Central Local Offline Cache Manager
class OfflineCacheManager {
  static final OfflineCacheManager _instance = OfflineCacheManager._internal();
  factory OfflineCacheManager({ConnectivityService? connectivity}) {
    if (connectivity != null) _instance._connectivity = connectivity;
    return _instance;
  }
  OfflineCacheManager._internal() : _connectivity = ConnectivityService();

  ConnectivityService _connectivity;
  final Map<String, CacheEntry<dynamic>> _memoryCache = {};

  /// Store data in local cache with TTL
  Future<void> put<T>(String key, T data, {Duration ttl = const Duration(hours: 12)}) async {
    _memoryCache[key] = CacheEntry<T>(
      data: data,
      cachedAt: DateTime.now(),
      ttl: ttl,
    );
  }

  /// Retrieve data from local cache if present and not expired
  Future<T?> get<T>(String key, {bool ignoreExpiration = false}) async {
    final entry = _memoryCache[key];
    if (entry == null) return null;

    if (!ignoreExpiration && entry.isExpired) {
      _memoryCache.remove(key);
      return null;
    }

    return entry.data as T?;
  }

  /// Check if cache has non-expired key
  bool contains(String key) {
    final entry = _memoryCache[key];
    if (entry == null) return false;
    if (entry.isExpired) {
      _memoryCache.remove(key);
      return false;
    }
    return true;
  }

  /// Remove item from cache
  Future<void> remove(String key) async {
    _memoryCache.remove(key);
  }

  /// Invalidate all cached data
  Future<void> clear() async {
    _memoryCache.clear();
  }

  /// Fetch data according to the specified Cache Policy with automatic fallback
  Future<T> fetchWithPolicy<T>({
    required String key,
    required Future<T> Function() networkFetch,
    CachePolicy policy = CachePolicy.networkFirst,
    Duration ttl = const Duration(hours: 12),
  }) async {
    switch (policy) {
      case CachePolicy.cacheFirst:
        final cached = await get<T>(key);
        if (cached != null) return cached;
        final networkData = await networkFetch();
        await put<T>(key, networkData, ttl: ttl);
        return networkData;

      case CachePolicy.networkFirst:
        if (_connectivity.isOnline) {
          try {
            final networkData = await networkFetch();
            await put<T>(key, networkData, ttl: ttl);
            return networkData;
          } catch (_) {
            // Fallback to cache on network error
            final fallback = await get<T>(key, ignoreExpiration: true);
            if (fallback != null) return fallback;
            rethrow;
          }
        } else {
          // Offline fallback
          final fallback = await get<T>(key, ignoreExpiration: true);
          if (fallback != null) return fallback;
          throw Exception('لا يوجد اتصال بالشبكة ولا تتوفر بيانات مخزنة محلياً لهذا المورد');
        }

      case CachePolicy.cacheOnly:
        final cached = await get<T>(key, ignoreExpiration: true);
        if (cached != null) return cached;
        throw Exception('البيانات غير متوفرة في التخزين المؤقت المحلي');

      case CachePolicy.networkOnly:
        final networkData = await networkFetch();
        await put<T>(key, networkData, ttl: ttl);
        return networkData;
    }
  }
}
