import 'dart:io';
import 'network_interface_info.dart';

/// Manages the discovery of local network interfaces for the LocalServer.
class NetworkManager {
  /// Retrieves the most appropriate local network interface.
  /// Prioritizes Wi-Fi or Hotspot interfaces (e.g., wlan0, ap0, swlan0).
  /// Excludes loopback addresses.
  Future<NetworkInterfaceInfo?> getActiveLocalInterface() async {
    try {
      // Get all available network interfaces
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );

      if (interfaces.isEmpty) {
        return null;
      }

      // Look for preferred interfaces (wlan, ap, swlan)
      for (final interface in interfaces) {
        final name = interface.name.toLowerCase();
        final isPreferred = name.contains('wlan') || name.contains('ap') || name.contains('swlan');
        
        if (isPreferred && interface.addresses.isNotEmpty) {
          return NetworkInterfaceInfo(
            interfaceName: interface.name,
            ipAddress: interface.addresses.first.address,
            isWifiOrHotspot: true,
          );
        }
      }

      // Fallback: Return the first available IPv4 interface if preferred is not found
      // We will mark it as isWifiOrHotspot: false
      for (final interface in interfaces) {
        if (interface.addresses.isNotEmpty) {
          return NetworkInterfaceInfo(
            interfaceName: interface.name,
            ipAddress: interface.addresses.first.address,
            isWifiOrHotspot: false,
          );
        }
      }

      return null;
    } catch (e) {
      // Return null as network is unresolvable or permissions are denied.
      return null;
    }
  }

  /// Checks if the device has an active network connection suitable for LocalServer.
  Future<bool> isNetworkReady() async {
    final activeInterface = await getActiveLocalInterface();
    return activeInterface != null;
  }
}
