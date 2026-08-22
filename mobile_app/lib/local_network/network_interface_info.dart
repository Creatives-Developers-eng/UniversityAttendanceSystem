

/// Holds information about a discovered local network interface.
class NetworkInterfaceInfo {
  final String interfaceName;
  final String ipAddress;
  final bool isWifiOrHotspot;

  const NetworkInterfaceInfo({
    required this.interfaceName,
    required this.ipAddress,
    required this.isWifiOrHotspot,
  });

  @override
  String toString() {
    return 'NetworkInterfaceInfo(interfaceName: $interfaceName, ipAddress: $ipAddress, isWifiOrHotspot: $isWifiOrHotspot)';
  }
}
