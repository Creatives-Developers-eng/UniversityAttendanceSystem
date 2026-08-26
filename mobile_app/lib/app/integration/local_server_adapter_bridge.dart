import 'dart:async';

/// Local Server Connection Status
enum LocalServerConnectionState {
  disconnected,
  connecting,
  connected,
  error,
}

/// Local Server Runtime Status
class LocalServerStatus {
  final LocalServerConnectionState state;
  final String? serverAddress;
  final int? port;
  final int connectedDevices;
  final DateTime? lastHeartbeat;
  final String? errorMessage;

  const LocalServerStatus({
    required this.state,
    this.serverAddress,
    this.port,
    this.connectedDevices = 0,
    this.lastHeartbeat,
    this.errorMessage,
  });

  bool get isConnected => state == LocalServerConnectionState.connected;

  Map<String, dynamic> toJson() {
    return {
      'state': state.name,
      'server_address': serverAddress,
      'port': port,
      'connected_devices': connectedDevices,
      'last_heartbeat': lastHeartbeat?.toIso8601String(),
      'error_message': errorMessage,
    };
  }
}

/// Discovered Device on Local Network
class DiscoveredDevice {
  final String deviceId;
  final String deviceName;
  final String ipAddress;
  final int port;
  final String role;

  const DiscoveredDevice({
    required this.deviceId,
    required this.deviceName,
    required this.ipAddress,
    required this.port,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'device_id': deviceId,
      'device_name': deviceName,
      'ip_address': ipAddress,
      'port': port,
      'role': role,
    };
  }
}

/// Abstract Integration Contract for Local Server (Owner: Mohammed Al-Aidrous)
///
/// This adapter defines the interface boundary between the Mobile App (Owab)
/// and the Local Server module (Mohammed Al-Aidrous). The actual implementation
/// resides in `mobile_app/lib/local_server/` which is owned by Al-Aidrous.
abstract class ILocalServerIntegrationAdapter {
  /// Get current local server status
  Future<LocalServerStatus> getStatus();

  /// Connect to the local attendance server
  Future<bool> connect({required String serverAddress, required int port});

  /// Disconnect from local server
  Future<void> disconnect();

  /// Discover devices on local network
  Future<List<DiscoveredDevice>> discoverDevices();

  /// Send attendance batch to local server for relay to backend
  Future<bool> sendAttendanceBatch(Map<String, dynamic> batchPayload);

  /// Stream of server status changes
  Stream<LocalServerStatus> get onStatusChanged;
}

/// Mock Local Server Adapter for Development & Testing (No Network Dependency)
class MockLocalServerAdapter implements ILocalServerIntegrationAdapter {
  LocalServerConnectionState _state = LocalServerConnectionState.disconnected;
  final StreamController<LocalServerStatus> _controller =
      StreamController<LocalServerStatus>.broadcast();

  @override
  Future<LocalServerStatus> getStatus() async {
    return LocalServerStatus(
      state: _state,
      serverAddress: _state == LocalServerConnectionState.connected ? '192.168.1.100' : null,
      port: _state == LocalServerConnectionState.connected ? 8080 : null,
      connectedDevices: _state == LocalServerConnectionState.connected ? 3 : 0,
      lastHeartbeat: _state == LocalServerConnectionState.connected ? DateTime.now() : null,
    );
  }

  @override
  Future<bool> connect({required String serverAddress, required int port}) async {
    _state = LocalServerConnectionState.connecting;
    _controller.add(LocalServerStatus(state: _state));

    await Future<void>.delayed(const Duration(milliseconds: 100));

    _state = LocalServerConnectionState.connected;
    final status = LocalServerStatus(
      state: _state,
      serverAddress: serverAddress,
      port: port,
      connectedDevices: 3,
      lastHeartbeat: DateTime.now(),
    );
    _controller.add(status);
    return true;
  }

  @override
  Future<void> disconnect() async {
    _state = LocalServerConnectionState.disconnected;
    _controller.add(LocalServerStatus(state: _state));
  }

  @override
  Future<List<DiscoveredDevice>> discoverDevices() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return const [
      DiscoveredDevice(
        deviceId: 'dev-mock-01',
        deviceName: 'جهاز بصمة المعمل A',
        ipAddress: '192.168.1.101',
        port: 8080,
        role: 'biometric_scanner',
      ),
      DiscoveredDevice(
        deviceId: 'dev-mock-02',
        deviceName: 'جهاز المندوب الرئيسي',
        ipAddress: '192.168.1.102',
        port: 8080,
        role: 'delegate_device',
      ),
    ];
  }

  @override
  Future<bool> sendAttendanceBatch(Map<String, dynamic> batchPayload) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return true;
  }

  @override
  Stream<LocalServerStatus> get onStatusChanged => _controller.stream;

  void dispose() {
    _controller.close();
  }
}
