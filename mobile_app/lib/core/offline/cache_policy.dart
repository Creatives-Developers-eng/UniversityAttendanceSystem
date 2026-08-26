/// Cache Invalidation and Retrieval Policy Strategy
enum CachePolicy {
  /// Always try cache first; fallback to network only if expired or absent
  cacheFirst,

  /// Always try network first; fallback to cache if offline or error occurs
  networkFirst,

  /// Only read from local cache, never hit network
  cacheOnly,

  /// Always fetch from network and overwrite cache
  networkOnly,
}
