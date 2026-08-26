import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_network/network_interface_info.dart';
import 'package:mobile_app/local_network/network_manager.dart';

class _MockInternetAddress implements InternetAddress {
  @override
  final String address;
  @override
  final String host = '';
  @override
  final InternetAddressType type = InternetAddressType.IPv4;
  @override
  final bool isLoopback;

  _MockInternetAddress({
    required this.address,
    this.isLoopback = false,
  });

  @override
  Uint8List get rawAddress => Uint8List.fromList(address.split('.').map(int.parse).toList());

  @override
  bool get isLinkLocal => false;

  @override
  bool get isMulticast => false;

  @override
  Future<InternetAddress> reverse() async => this;
}

class _MockNetworkInterface implements NetworkInterface {
  @override
  final String name;
  @override
  final int index = 1;
  @override
  final List<InternetAddress> addresses;

  _MockNetworkInterface({
    required this.name,
    required this.addresses,
  });
}

void main() {
  group('Task 01: Local Network Manager & IP Extraction Tests', () {
    test('NetworkInterfaceInfo JSON serialization and helper properties', () {
      const info = NetworkInterfaceInfo(
        name: 'wlan0',
        ipAddress: '192.168.1.15',
        subnetMask: '255.255.255.0',
        type: NetworkInterfaceType.wifi,
        isLoopback: false,
      );

      expect(info.isUsableLocalLan, isTrue);
      expect(info.isLoopback, isFalse);

      final json = info.toJson();
      expect(json['name'], 'wlan0');
      expect(json['ip_address'], '192.168.1.15');
      expect(json['type'], 'wifi');

      final reconstructed = NetworkInterfaceInfo.fromJson(json);
      expect(reconstructed.name, 'wlan0');
      expect(reconstructed.ipAddress, '192.168.1.15');
      expect(reconstructed.type, NetworkInterfaceType.wifi);
    });

    test('NetworkManager resolves Hotspot interface as top priority', () async {
      final mockInterfaces = [
        _MockNetworkInterface(
          name: 'lo',
          addresses: [_MockInternetAddress(address: '127.0.0.1', isLoopback: true)],
        ),
        _MockNetworkInterface(
          name: 'wlan0',
          addresses: [_MockInternetAddress(address: '192.168.1.50')],
        ),
        _MockNetworkInterface(
          name: 'swlan0', // Hotspot interface name
          addresses: [_MockInternetAddress(address: '192.168.43.1')],
        ),
      ];

      final manager = NetworkManager.custom(
        interfaceFetcher: ({
          bool includeLoopback = false,
          bool includeLinkLocal = false,
          InternetAddressType type = InternetAddressType.IPv4,
        }) async {
          return mockInterfaces;
        },
      );

      final primary = await manager.getPrimaryLocalInterface();
      expect(primary, isNotNull);
      expect(primary!.type, NetworkInterfaceType.hotspot);
      expect(primary.ipAddress, '192.168.43.1');

      final ip = await manager.getPrimaryLocalIp();
      expect(ip, '192.168.43.1');
      expect(await manager.isNetworkReady(), isTrue);
    });

    test('NetworkManager falls back to Wi-Fi when Hotspot is inactive', () async {
      final mockInterfaces = [
        _MockNetworkInterface(
          name: 'lo',
          addresses: [_MockInternetAddress(address: '127.0.0.1', isLoopback: true)],
        ),
        _MockNetworkInterface(
          name: 'wlan0',
          addresses: [_MockInternetAddress(address: '10.0.0.25')],
        ),
      ];

      final manager = NetworkManager.custom(
        interfaceFetcher: ({
          bool includeLoopback = false,
          bool includeLinkLocal = false,
          InternetAddressType type = InternetAddressType.IPv4,
        }) async {
          return mockInterfaces;
        },
      );

      final ip = await manager.getPrimaryLocalIp();
      expect(ip, '10.0.0.25');
      expect(await manager.isNetworkReady(), isTrue);
    });

    test('NetworkManager falls back to loopback when no LAN interface available', () async {
      final mockInterfaces = [
        _MockNetworkInterface(
          name: 'lo',
          addresses: [_MockInternetAddress(address: '127.0.0.1', isLoopback: true)],
        ),
      ];

      final manager = NetworkManager.custom(
        interfaceFetcher: ({
          bool includeLoopback = false,
          bool includeLinkLocal = false,
          InternetAddressType type = InternetAddressType.IPv4,
        }) async {
          return includeLoopback ? mockInterfaces : [];
        },
      );

      final ip = await manager.getPrimaryLocalIp();
      expect(ip, '127.0.0.1');
      expect(await manager.isNetworkReady(), isFalse);
    });

    test('calculateBroadcastAddress calculates correct directed broadcast', () {
      final manager = NetworkManager();

      final bc1 = manager.calculateBroadcastAddress('192.168.43.15', '255.255.255.0');
      expect(bc1, '192.168.43.255');

      final bc2 = manager.calculateBroadcastAddress('10.0.0.45', '255.0.0.0');
      expect(bc2, '10.255.255.255');

      final bcInvalid = manager.calculateBroadcastAddress('invalid_ip');
      expect(bcInvalid, '255.255.255.255');
    });

    test('estimateGatewayIp estimates valid router/hotspot gateway', () {
      final manager = NetworkManager();

      expect(manager.estimateGatewayIp('192.168.43.88'), '192.168.43.1');
      expect(manager.estimateGatewayIp('10.0.2.15'), '10.0.2.1');
    });
  });
}
