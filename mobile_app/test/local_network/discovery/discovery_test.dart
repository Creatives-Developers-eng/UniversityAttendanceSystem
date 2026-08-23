import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_network/discovery/service_beacon.dart';
import '../../../lib/local_network/discovery/discovery_broadcaster.dart';
import '../../../lib/local_network/discovery/discovery_client.dart';

void main() {
  group('Local Discovery Protocol Tests', () {
    late DiscoveryBroadcaster broadcaster;
    late DiscoveryClient client;

    setUp(() {
      broadcaster = DiscoveryBroadcaster();
      client = DiscoveryClient();
    });

    tearDown(() {
      broadcaster.stop();
      client.stop();
    });

    test('Beacon serialization and deserialization', () {
      final beacon = ServiceBeacon(
        sessionId: 'session-123',
        ip: '192.168.1.100',
        port: 8080,
        timestamp: 1620000000000,
      );

      final jsonString = beacon.toJson();
      final restored = ServiceBeacon.fromJson(jsonString);

      expect(restored.sessionId, 'session-123');
      expect(restored.ip, '192.168.1.100');
      expect(restored.port, 8080);
      expect(restored.timestamp, 1620000000000);
    });

    test('Broadcaster and Client successful discovery loop', () async {
      // 1. Setup a beacon
      final testBeacon = ServiceBeacon(
        sessionId: 'test-session-uuid',
        ip: '127.0.0.1',
        port: 8080,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      // 2. Start broadcasting (interval 100ms for fast testing)
      await broadcaster.startBroadcasting(testBeacon, interval: const Duration(milliseconds: 100));

      // 3. Client starts listening and should discover the beacon quickly
      final discoveredBeacon = await client.discoverServer(timeout: const Duration(seconds: 2));

      // 4. Verification
      expect(discoveredBeacon.sessionId, 'test-session-uuid');
      expect(discoveredBeacon.ip, '127.0.0.1');
      expect(discoveredBeacon.port, 8080);
    });
  });
}
