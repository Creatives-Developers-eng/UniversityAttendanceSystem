import 'dart:async';
import 'dart:io';
import 'network_interface_info.dart';

typedef InterfaceFetcher = Future<List<NetworkInterface>> Function({
  bool includeLoopback,
  bool includeLinkLocal,
  InternetAddressType type,
});

/// Manager responsible for extracting and resolving device local network interfaces,
/// Wi-Fi/Hotspot IP addresses, subnet information, and broadcast addresses.
class NetworkManager {
  static final NetworkManager _instance = NetworkManager._internal();
  factory NetworkManager() => _instance;

  final InterfaceFetcher _interfaceFetcher;

  NetworkManager._internal({InterfaceFetcher? interfaceFetcher})
      : _interfaceFetcher = interfaceFetcher ?? NetworkInterface.list;

  /// Factory for testing with custom mock interface providers
  factory NetworkManager.custom({required InterfaceFetcher interfaceFetcher}) {
    return NetworkManager._internal(interfaceFetcher: interfaceFetcher);
  }

  /// Lists all active network interfaces filtered by IPv4
  Future<List<NetworkInterfaceInfo>> getAvailableInterfaces({
    bool includeLoopback = false,
  }) async {
    try {
      final systemInterfaces = await _interfaceFetcher(
        includeLoopback: includeLoopback,
        includeLinkLocal: false,
        type: InternetAddressType.IPv4,
      );

      final List<NetworkInterfaceInfo> result = [];

      for (final iface in systemInterfaces) {
        for (final addr in iface.addresses) {
          if (addr.type == InternetAddressType.IPv4) {
            final info = NetworkInterfaceInfo.fromSystemInterface(iface, addr);
            if (includeLoopback || !info.isLoopback) {
              result.add(info);
            }
          }
        }
      }

      return result;
    } catch (_) {
      return [];
    }
  }

  /// Finds the primary local interface best suited for hosting the local server or connecting to it.
  /// Priority:
  /// 1. Active Hotspot (AP / swlan / 192.168.43.x)
  /// 2. Active Wi-Fi (wlan / 192.168.x.x / 10.x.x.x / 172.x.x.x)
  /// 3. Active Ethernet
  /// 4. Any other non-loopback interface
  /// 5. Loopback fallback
  Future<NetworkInterfaceInfo?> getPrimaryLocalInterface() async {
    final interfaces = await getAvailableInterfaces(includeLoopback: true);

    if (interfaces.isEmpty) return null;

    // 1. Hotspot Interface
    try {
      final hotspot = interfaces.firstWhere(
        (i) => i.type == NetworkInterfaceType.hotspot,
      );
      return hotspot;
    } catch (_) {}

    // 2. Wi-Fi Interface
    try {
      final wifi = interfaces.firstWhere(
        (i) => i.type == NetworkInterfaceType.wifi,
      );
      return wifi;
    } catch (_) {}

    // 3. Ethernet Interface
    try {
      final eth = interfaces.firstWhere(
        (i) => i.type == NetworkInterfaceType.ethernet,
      );
      return eth;
    } catch (_) {}

    // 4. Any usable non-loopback
    try {
      final anyUsable = interfaces.firstWhere((i) => !i.isLoopback);
      return anyUsable;
    } catch (_) {}

    // 5. Fallback to first available
    return interfaces.first;
  }

  /// Resolves the primary local IPv4 address as a string (default fallback: '127.0.0.1')
  Future<String> getPrimaryLocalIp() async {
    final iface = await getPrimaryLocalInterface();
    return iface?.ipAddress ?? '127.0.0.1';
  }

  /// Checks whether there is an active usable local network (Wi-Fi or Hotspot)
  Future<bool> isNetworkReady() async {
    final iface = await getPrimaryLocalInterface();
    return iface != null && iface.isUsableLocalLan;
  }

  /// Calculates the directed broadcast address for a given IP and Subnet mask
  /// e.g., IP: 192.168.43.15, Mask: 255.255.255.0 -> Broadcast: 192.168.43.255
  String calculateBroadcastAddress(
    String ipAddress, [
    String subnetMask = '255.255.255.0',
  ]) {
    try {
      final ipParts = ipAddress.split('.').map(int.parse).toList();
      final maskParts = subnetMask.split('.').map(int.parse).toList();

      if (ipParts.length != 4 || maskParts.length != 4) {
        return '255.255.255.255';
      }

      final broadcastParts = List<int>.generate(4, (i) {
        final netPart = ipParts[i] & maskParts[i];
        final hostPart = (~maskParts[i]) & 0xFF;
        return netPart | hostPart;
      });

      return broadcastParts.join('.');
    } catch (_) {
      return '255.255.255.255';
    }
  }

  /// Computes default gateway IP from local IP assuming standard /24 subnet
  /// e.g., 192.168.43.55 -> 192.168.43.1
  String estimateGatewayIp(String ipAddress) {
    try {
      final parts = ipAddress.split('.');
      if (parts.length == 4) {
        return '${parts[0]}.${parts[1]}.${parts[2]}.1';
      }
    } catch (_) {}
    return '192.168.43.1';
  }
}
