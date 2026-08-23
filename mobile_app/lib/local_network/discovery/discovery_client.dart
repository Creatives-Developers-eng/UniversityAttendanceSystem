import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'service_beacon.dart';

/// Listens for UDP broadcasts to discover the local server's [ServiceBeacon].
class DiscoveryClient {
  static const int broadcastPort = 8888;
  RawDatagramSocket? _socket;

  /// Starts listening for beacons and completes with the first valid [ServiceBeacon] received.
  /// Throws [TimeoutException] if no beacon is received within [timeout].
  Future<ServiceBeacon> discoverServer({Duration timeout = const Duration(seconds: 10)}) async {
    final completer = Completer<ServiceBeacon>();
    
    // Bind to the broadcast port with reusePort enabled to allow multiple listeners if needed.
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, broadcastPort, reusePort: true);
    
    _socket?.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        final datagram = _socket?.receive();
        if (datagram != null) {
          try {
            final payloadString = utf8.decode(datagram.data);
            final beacon = ServiceBeacon.fromJson(payloadString);
            if (!completer.isCompleted) {
              completer.complete(beacon);
              stop(); // Stop listening once we found it
            }
          } catch (e) {
            // Ignore invalid packets
          }
        }
      }
    });

    return completer.future.timeout(timeout, onTimeout: () {
      stop();
      throw TimeoutException('Discovery timed out. No server found.');
    });
  }

  /// Stops listening.
  void stop() {
    _socket?.close();
    _socket = null;
  }
}
