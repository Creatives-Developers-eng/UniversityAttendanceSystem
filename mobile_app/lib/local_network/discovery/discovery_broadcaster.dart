import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'service_beacon.dart';

/// Broadcasts [ServiceBeacon] over UDP to allow clients to discover the local server.
class DiscoveryBroadcaster {
  static const int broadcastPort = 8888;
  RawDatagramSocket? _socket;
  Timer? _timer;

  /// Starts broadcasting the [beacon] every [interval].
  Future<void> startBroadcasting(ServiceBeacon beacon, {Duration interval = const Duration(seconds: 2)}) async {
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    _socket?.broadcastEnabled = true;
    
    final payload = utf8.encode(beacon.toJson());
    final broadcastAddress = InternetAddress('255.255.255.255');

    _timer = Timer.periodic(interval, (_) {
      _socket?.send(payload, broadcastAddress, broadcastPort);
    });
  }

  /// Stops the broadcasting.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _socket?.close();
    _socket = null;
  }
}
