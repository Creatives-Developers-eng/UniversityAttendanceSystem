import 'dart:io';

/// Classification of local network interface types
enum NetworkInterfaceType {
  wifi,
  hotspot,
  ethernet,
  cellular,
  loopback,
  other,
}

/// Represents information about a local network interface on the device
class NetworkInterfaceInfo {
  final String name;
  final String ipAddress;
  final String subnetMask;
  final NetworkInterfaceType type;
  final bool isLoopback;

  const NetworkInterfaceInfo({
    required this.name,
    required this.ipAddress,
    this.subnetMask = '255.255.255.0',
    required this.type,
    this.isLoopback = false,
  });

  /// Factory from dart:io NetworkInterface and InternetAddress
  factory NetworkInterfaceInfo.fromSystemInterface(
    NetworkInterface iface,
    InternetAddress addr,
  ) {
    final lowerName = iface.name.toLowerCase();
    final isLoop = addr.isLoopback || lowerName.contains('lo');

    NetworkInterfaceType ifaceType = NetworkInterfaceType.other;
    if (isLoop) {
      ifaceType = NetworkInterfaceType.loopback;
    } else if (lowerName.contains('ap') ||
        lowerName.contains('softap') ||
        lowerName.contains('swlan') ||
        addr.address.startsWith('192.168.43.')) {
      ifaceType = NetworkInterfaceType.hotspot;
    } else if (lowerName.contains('wlan') ||
        lowerName.contains('wifi') ||
        lowerName.contains('wi-fi') ||
        lowerName.contains('wl')) {
      ifaceType = NetworkInterfaceType.wifi;
    } else if (lowerName.contains('eth') || lowerName.contains('en')) {
      ifaceType = NetworkInterfaceType.ethernet;
    } else if (lowerName.contains('rmnet') || lowerName.contains('pdp')) {
      ifaceType = NetworkInterfaceType.cellular;
    }

    return NetworkInterfaceInfo(
      name: iface.name,
      ipAddress: addr.address,
      subnetMask: '255.255.255.0',
      type: ifaceType,
      isLoopback: isLoop,
    );
  }

  /// Whether this interface represents an active usable local LAN / Hotspot interface
  bool get isUsableLocalLan =>
      !isLoopback &&
      (type == NetworkInterfaceType.hotspot ||
          type == NetworkInterfaceType.wifi ||
          type == NetworkInterfaceType.ethernet);

  Map<String, dynamic> toJson() => {
        'name': name,
        'ip_address': ipAddress,
        'subnet_mask': subnetMask,
        'type': type.name,
        'is_loopback': isLoopback,
      };

  factory NetworkInterfaceInfo.fromJson(Map<String, dynamic> json) {
    return NetworkInterfaceInfo(
      name: json['name'] as String? ?? 'unknown',
      ipAddress: json['ip_address'] as String? ?? '127.0.0.1',
      subnetMask: json['subnet_mask'] as String? ?? '255.255.255.0',
      type: NetworkInterfaceType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => NetworkInterfaceType.other,
      ),
      isLoopback: json['is_loopback'] as bool? ?? false,
    );
  }

  @override
  String toString() =>
      'NetworkInterfaceInfo($name, IP: $ipAddress, Type: ${type.name}, Loopback: $isLoopback)';
}
