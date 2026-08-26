import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/offline/cache_policy.dart';
import 'package:mobile_app/core/offline/connectivity_service.dart';
import 'package:mobile_app/core/offline/offline_banner.dart';
import 'package:mobile_app/core/offline/offline_cache_manager.dart';

void main() {
  group('Task 09: Offline-First Boundaries & Local Cache Tests', () {
    late OfflineCacheManager cacheManager;
    late ConnectivityService connectivity;

    setUp(() async {
      connectivity = ConnectivityService();
      connectivity.setConnectionStatus(true);
      cacheManager = OfflineCacheManager(connectivity: connectivity);
      await cacheManager.clear();
    });

    test('CachePolicy enum integrity', () {
      expect(CachePolicy.values.contains(CachePolicy.cacheFirst), true);
      expect(CachePolicy.values.contains(CachePolicy.networkFirst), true);
      expect(CachePolicy.values.contains(CachePolicy.cacheOnly), true);
      expect(CachePolicy.values.contains(CachePolicy.networkOnly), true);
    });

    test('ConnectivityService status transitions and stream', () async {
      expect(connectivity.isOnline, true);

      final statuses = <NetworkStatus>[];
      final sub = connectivity.onStatusChanged.listen(statuses.add);

      connectivity.setConnectionStatus(false);
      expect(connectivity.isOnline, false);

      connectivity.setConnectionStatus(true);
      expect(connectivity.isOnline, true);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(statuses.length, 2);
      expect(statuses[0], NetworkStatus.offline);
      expect(statuses[1], NetworkStatus.online);

      await sub.cancel();
    });

    test('OfflineCacheManager CRUD operations', () async {
      expect(await cacheManager.get<String>('user_profile'), null);
      expect(cacheManager.contains('user_profile'), false);

      await cacheManager.put<String>('user_profile', '{"id":"u1","name":"Ali"}');
      expect(cacheManager.contains('user_profile'), true);
      expect(await cacheManager.get<String>('user_profile'), '{"id":"u1","name":"Ali"}');

      await cacheManager.remove('user_profile');
      expect(cacheManager.contains('user_profile'), false);
      expect(await cacheManager.get<String>('user_profile'), null);

      await cacheManager.put<int>('k1', 10);
      await cacheManager.put<int>('k2', 20);
      await cacheManager.clear();
      expect(cacheManager.contains('k1'), false);
      expect(cacheManager.contains('k2'), false);
    });

    test('OfflineCacheManager TTL expiration behavior', () async {
      await cacheManager.put<String>(
        'expiring_key',
        'test_value',
        ttl: const Duration(milliseconds: 50),
      );

      expect(await cacheManager.get<String>('expiring_key'), 'test_value');

      // Wait past TTL
      await Future<void>.delayed(const Duration(milliseconds: 70));

      expect(await cacheManager.get<String>('expiring_key'), null);
      // Can still be retrieved with ignoreExpiration if needed for offline emergency
      expect(await cacheManager.get<String>('expiring_key', ignoreExpiration: true), null);
    });

    test('OfflineCacheManager fetchWithPolicy cacheFirst and networkFirst', () async {
      int networkHits = 0;
      Future<String> mockNetworkCall() async {
        networkHits++;
        return 'network_data_v$networkHits';
      }

      // 1. cacheFirst
      final res1 = await cacheManager.fetchWithPolicy<String>(
        key: 'policy_key',
        networkFetch: mockNetworkCall,
        policy: CachePolicy.cacheFirst,
      );
      expect(res1, 'network_data_v1');
      expect(networkHits, 1);

      // Second call should return cached data without hitting network
      final res2 = await cacheManager.fetchWithPolicy<String>(
        key: 'policy_key',
        networkFetch: mockNetworkCall,
        policy: CachePolicy.cacheFirst,
      );
      expect(res2, 'network_data_v1');
      expect(networkHits, 1);

      // 2. networkFirst when online
      final res3 = await cacheManager.fetchWithPolicy<String>(
        key: 'policy_key',
        networkFetch: mockNetworkCall,
        policy: CachePolicy.networkFirst,
      );
      expect(res3, 'network_data_v2');
      expect(networkHits, 2);

      // 3. networkFirst when offline -> fallback to cache
      connectivity.setConnectionStatus(false);
      final res4 = await cacheManager.fetchWithPolicy<String>(
        key: 'policy_key',
        networkFetch: mockNetworkCall,
        policy: CachePolicy.networkFirst,
      );
      expect(res4, 'network_data_v2'); // Returns cached
      expect(networkHits, 2); // Network was not hit while offline
    });

    testWidgets('OfflineBanner displays banner when disconnected', (tester) async {
      connectivity.setConnectionStatus(false);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: OfflineBanner(
              child: Center(child: Text('محتوى الشاشة')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أنت تعمل الآن في وضع عدم الاتصال (Offline Mode) • البيانات محفوظة محلياً'), findsOneWidget);
      expect(find.text('محتوى الشاشة'), findsOneWidget);
    });
  });
}
