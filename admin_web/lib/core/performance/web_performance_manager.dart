import 'dart:async';

/// Cache Entry with Time-To-Live (TTL)
class _CacheEntry<T> {
  final T data;
  final DateTime expiresAt;

  _CacheEntry(this.data, Duration ttl) : expiresAt = DateTime.now().add(ttl);

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}

/// WebPerformanceManager: High-Efficiency In-Memory Caching, List Virtualization / Pagination, and Debounce Throttling
class WebPerformanceManager {
  final Map<String, _CacheEntry<dynamic>> _cache = {};
  Timer? _debounceTimer;

  /// Retrieves cached item if not expired
  T? get<T>(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _cache.remove(key);
      return null;
    }
    return entry.data as T?;
  }

  /// Stores item in cache with specified TTL (default 5 minutes)
  void set<T>(String key, T value, {Duration ttl = const Duration(minutes: 5)}) {
    _cache[key] = _CacheEntry<T>(value, ttl);
  }

  /// Invalidates a specific cache key or all cache
  void invalidate([String? key]) {
    if (key != null) {
      _cache.remove(key);
    } else {
      _cache.clear();
    }
  }

  /// Splits massive datasets into virtual pages for high-speed rendering
  static List<T> paginateList<T>(
    List<T> source, {
    int page = 0,
    int pageSize = 25,
  }) {
    if (source.isEmpty || pageSize <= 0) return const [];
    final startIndex = page * pageSize;
    if (startIndex >= source.length) return const [];
    final endIndex = (startIndex + pageSize < source.length)
        ? startIndex + pageSize
        : source.length;
    return source.sublist(startIndex, endIndex);
  }

  /// Computes total pages for a dataset
  static int computeTotalPages(int totalItems, int pageSize) {
    if (totalItems <= 0 || pageSize <= 0) return 0;
    return (totalItems / pageSize).ceil();
  }

  /// Throttles rapid search queries to prevent REST API flooding
  void debounce({
    Duration duration = const Duration(milliseconds: 300),
    required void Function() action,
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, action);
  }

  /// Disposes timers and clears memory
  void dispose() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _cache.clear();
  }
}
