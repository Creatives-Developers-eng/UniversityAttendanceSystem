import 'dart:async';
import 'dart:io';
import '../network_manager.dart';
import 'service_beacon.dart';

/// Broadcasts UDP discovery beacons on the local network (Delegate device side)
class DiscoveryBroadcaster {
  static const int defaultDiscoveryPort = 8888;

  final NetworkManager _networkManager;
  RawDatagramSocket? _socket;
  Timer? _timer;
  ServiceBeacon? _activeBeacon;
  int _broadcastPort = defaultDiscoveryPort;

  DiscoveryBroadcaster({NetworkManager? networkManager})
      : _networkManager = networkManager ?? NetworkManager();

  /// Whether the broadcaster is actively sending beacons
  bool get isBroadcasting => _timer != null && _timer!.isActive;

  /// Current active beacon payload
  ServiceBeacon? get activeBeacon => _activeBeacon;

  /// Starts broadcasting the beacon over UDP on the local network
  Future<void> startBroadcasting({
    required ServiceBeacon beacon,
    int broadcastPort = defaultDiscoveryPort,
    Duration interval = const Duration(seconds: 1),
    String? customBroadcastAddress,
  }) async {
    await stopBroadcasting();

    _activeBeacon = beacon;
    _broadcastPort = broadcastPort;

    try {
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,
        reuseAddress: true,
      );
      _socket!.broadcastEnabled = true;

      // Determine broadcast address
      String targetBroadcast = customBroadcastAddress ??
          _networkManager.calculateBroadcastAddress(beacon.serverIp);

      // Perform initial broadcast immediately
      _sendBeacon(targetBroadcast);

      // Schedule recurring broadcasts
      _timer = Timer.periodic(interval, (_) {
        _sendBeacon(targetBroadcast);
      });
    } catch (_) {
      await stopBroadcasting();
      rethrow;
    }
  }

  void _sendBeacon(String broadcastIp) {
    if (_socket == null || _activeBeacon == null) return;

    try {
      final bytes = _activeBeacon!.toDatagramBytes();
      final destination = InternetAddress(broadcastIp);
      _socket!.send(bytes, destination, _broadcastPort);
    } catch (_) {
      // Fallback to global broadcast if directed broadcast fails
      try {
        final bytes = _activeBeacon!.toDatagramBytes();
        _socket!.send(bytes, InternetAddress('255.255.255.255'), _broadcastPort);
      } catch (_) {}
    }
  }

  /// Updates the beacon being broadcasted without restarting the socket
  void updateBeacon(ServiceBeacon updatedBeacon) {
    _activeBeacon = updatedBeacon;
  }

  /// Stops broadcasting and closes socket
  Future<void> stopBroadcasting() async {
    _timer?.cancel();
    _timer = null;
    _socket?.close();
    _socket = null;
  }
}
