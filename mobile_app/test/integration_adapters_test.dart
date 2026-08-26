import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/integration/biometric_adapter_bridge.dart';
import 'package:mobile_app/app/integration/local_server_adapter_bridge.dart';
import 'package:mobile_app/app/integration/integration_registry.dart';

void main() {
  group('Task 11: Integration Adapters & Bridge Tests', () {
    late IntegrationRegistry registry;

    setUp(() {
      registry = IntegrationRegistry();
      registry.resetToDefaults();
    });

    test('MockBiometricAdapter scan lifecycle', () async {
      final adapter = MockBiometricAdapter();

      expect(await adapter.isAvailable(), true);

      // Scan before init should fail
      final failResult = await adapter.scan();
      expect(failResult.isSuccessful, false);
      expect(failResult.errorMessage != null && failResult.errorMessage!.contains('غير مهيأ'), true);

      // Initialize and scan
      await adapter.initialize();
      final successResult = await adapter.scan();
      expect(successResult.isSuccessful, true);
      expect(successResult.studentNumber, '44101001');
      expect(successResult.confidenceScore > 0.9, true);
      expect(successResult.biometricType, BiometricType.fingerprint);

      expect(await adapter.getEnrolledCount(), 45);

      // Verify JSON output
      final json = successResult.toJson();
      expect(json['is_successful'], true);
      expect(json['biometric_type'], 'fingerprint');

      await adapter.dispose();
    });

    test('MockLocalServerAdapter connect & discover lifecycle', () async {
      final adapter = MockLocalServerAdapter();

      // Check disconnected status
      final initialStatus = await adapter.getStatus();
      expect(initialStatus.isConnected, false);
      expect(initialStatus.connectedDevices, 0);

      // Connect
      final connected = await adapter.connect(serverAddress: '192.168.1.100', port: 8080);
      expect(connected, true);

      final connectedStatus = await adapter.getStatus();
      expect(connectedStatus.isConnected, true);
      expect(connectedStatus.serverAddress, '192.168.1.100');
      expect(connectedStatus.connectedDevices > 0, true);

      // Discover devices
      final devices = await adapter.discoverDevices();
      expect(devices.length, 2);
      expect(devices.first.role, 'biometric_scanner');

      // Send batch
      final sent = await adapter.sendAttendanceBatch(<String, dynamic>{'batch_id': 'test-123', 'items': <dynamic>[]});
      expect(sent, true);

      // Disconnect
      await adapter.disconnect();
      final disconnectedStatus = await adapter.getStatus();
      expect(disconnectedStatus.isConnected, false);

      adapter.dispose();
    });

    test('IntegrationRegistry adapter registration and retrieval', () {
      // Initially falls back to mock adapters
      expect(registry.hasBiometricAdapter, false);
      expect(registry.hasLocalServerAdapter, false);
      expect(registry.biometric is MockBiometricAdapter, true);
      expect(registry.localServer is MockLocalServerAdapter, true);

      // Register custom adapter
      final customBiometric = MockBiometricAdapter();
      registry.registerBiometric(customBiometric);
      expect(identical(registry.biometric, customBiometric), true);

      // Reset back to defaults
      registry.resetToDefaults();
      expect(registry.hasBiometricAdapter, false);
      expect(registry.hasLocalServerAdapter, false);
    });

    test('DiscoveredDevice and LocalServerStatus model integrity', () {
      const device = DiscoveredDevice(
        deviceId: 'dev-01',
        deviceName: 'جهاز بصمة',
        ipAddress: '192.168.1.50',
        port: 8080,
        role: 'biometric_scanner',
      );

      final json = device.toJson();
      expect(json['device_id'], 'dev-01');
      expect(json['role'], 'biometric_scanner');

      const status = LocalServerStatus(
        state: LocalServerConnectionState.connected,
        serverAddress: '192.168.1.100',
        port: 8080,
        connectedDevices: 5,
      );

      expect(status.isConnected, true);
      final statusJson = status.toJson();
      expect(statusJson['state'], 'connected');
      expect(statusJson['connected_devices'], 5);
    });
  });
}
