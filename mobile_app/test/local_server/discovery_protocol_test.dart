import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_network/discovery/discovery_broadcaster.dart';
import 'package:mobile_app/local_network/discovery/discovery_client.dart';
import 'package:mobile_app/local_network/discovery/service_beacon.dart';

void main() {
  group('Task 06: Local Discovery Protocol & Beacons Tests', () {
    test('ServiceBeacon serialization, deserialization, and datagram conversion', () {
      const beacon = ServiceBeacon(
        sessionId: 'session-beacon-uuid',
        serverIp: '192.168.43.1',
        port: 8080,
        mode: 'dynamic_qr',
        timestamp: 1770854400000,
        signature: 'hmac-checksum-123',
      );

      expect(beacon.baseUrl, 'http://192.168.43.1:8080');

      // 1. JSON
      final json = beacon.toJson();
      expect(json['session_id'], 'session-beacon-uuid');
      expect(json['ip'], '192.168.43.1');
      expect(json['port'], 8080);
      expect(json['mode'], 'dynamic_qr');
      expect(json['sig'], 'hmac-checksum-123');

      final reconstructed = ServiceBeacon.fromJson(json);
      expect(reconstructed.sessionId, beacon.sessionId);
      expect(reconstructed.serverIp, beacon.serverIp);
      expect(reconstructed.port, beacon.port);

      // 2. Datagram bytes
      final bytes = beacon.toDatagramBytes();
      final fromBytes = ServiceBeacon.fromDatagramBytes(bytes);
      expect(fromBytes, isNotNull);
      expect(fromBytes!.sessionId, 'session-beacon-uuid');
      expect(fromBytes.serverIp, '192.168.43.1');

      // 3. Corrupted bytes
      final corrupted = ServiceBeacon.fromDatagramBytes([0, 1, 2, 3]);
      expect(corrupted, isNull);
    });

    test('DiscoveryBroadcaster and DiscoveryClient communication on loopback', () async {
      const testPort = 18888; // Unique test port to avoid conflict

      final broadcaster = DiscoveryBroadcaster();
      final client = DiscoveryClient();

      final beaconToSend = ServiceBeacon(
        sessionId: 'session-loopback-999',
        serverIp: '127.0.0.1',
        port: 8080,
        mode: 'direct_biometric',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      );

      await client.startListening(listenPort: testPort);
      expect(client.isListening, isTrue);

      final futureReceived = client.onBeaconDiscovered.first;

      await broadcaster.startBroadcasting(
        beacon: beaconToSend,
        broadcastPort: testPort,
        customBroadcastAddress: '127.0.0.1',
        interval: const Duration(milliseconds: 100),
      );
      expect(broadcaster.isBroadcasting, isTrue);

      final received = await futureReceived.timeout(const Duration(seconds: 3));
      expect(received.sessionId, 'session-loopback-999');
      expect(received.mode, 'direct_biometric');
      expect(received.port, 8080);

      await broadcaster.stopBroadcasting();
      await client.stopListening();
      await client.dispose();

      expect(broadcaster.isBroadcasting, isFalse);
      expect(client.isListening, isFalse);
    });

    test('DiscoveryClient discoverFirst handles timeout gracefully when no broadcaster active', () async {
      final client = DiscoveryClient();

      final result = await client.discoverFirst(
        timeout: const Duration(milliseconds: 200),
        listenPort: 18889,
      );

      expect(result, isNull);
      await client.dispose();
    });
  });
}
