import 'dart:async';
import 'dart:io';
import 'service_beacon.dart';

/// Listens for UDP discovery beacons sent by the delegate server (Student device side)
class DiscoveryClient {
  static const int defaultDiscoveryPort = 8888;

  RawDatagramSocket? _socket;
  final StreamController<ServiceBeacon> _beaconController =
      StreamController<ServiceBeacon>.broadcast();

  /// Stream of discovered beacons
  Stream<ServiceBeacon> get onBeaconDiscovered => _beaconController.stream;

  /// Whether the client is currently listening
  bool get isListening => _socket != null;

  /// Starts listening for broadcast beacons on the given UDP port
  Future<void> startListening({
    int listenPort = defaultDiscoveryPort,
  }) async {
    if (isListening) return;

    try {
      _socket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        listenPort,
        reuseAddress: true,
        reusePort: !Platform.isWindows,
      );

      _socket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _socket?.receive();
          if (datagram != null) {
            final beacon = ServiceBeacon.fromDatagramBytes(datagram.data);
            if (beacon != null && !_beaconController.isClosed) {
              _beaconController.add(beacon);
            }
          }
        }
      });
    } catch (_) {
      await stopListening();
      rethrow;
    }
  }

  /// Discovers the first valid beacon within the specified timeout
  Future<ServiceBeacon?> discoverFirst({
    Duration timeout = const Duration(seconds: 4),
    int listenPort = defaultDiscoveryPort,
  }) async {
    final bool wasListening = isListening;
    if (!wasListening) {
      await startListening(listenPort: listenPort);
    }

    try {
      final beacon = await onBeaconDiscovered.first.timeout(timeout);
      return beacon;
    } on TimeoutException {
      return null;
    } finally {
      if (!wasListening) {
        await stopListening();
      }
    }
  }

  /// Stops listening for beacons and releases the socket
  Future<void> stopListening() async {
    _socket?.close();
    _socket = null;
  }

  /// Closes the client and all associated streams
  Future<void> dispose() async {
    await stopListening();
    if (!_beaconController.isClosed) {
      await _beaconController.close();
    }
  }
}
