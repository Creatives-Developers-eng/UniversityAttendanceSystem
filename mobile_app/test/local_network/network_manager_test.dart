import 'package:flutter_test/flutter_test.dart';
// Note: We use relative imports assuming standard structure, or package:mobile_app if it is named that way.
// We will use relative import since we don't know the package name exactly from context.
import '../../lib/local_network/network_manager.dart';
import '../../lib/local_network/network_interface_info.dart';

void main() {
  group('NetworkManager Tests', () {
    late NetworkManager networkManager;

    setUp(() {
      networkManager = NetworkManager();
    });

    test('getActiveLocalInterface should not throw', () async {
      // Since NetworkInterface.list() depends on the actual environment,
      // we can only test that it executes without throwing an exception.
      final interface = await networkManager.getActiveLocalInterface();
      
      if (interface != null) {
        expect(interface, isA<NetworkInterfaceInfo>());
        expect(interface.ipAddress.isNotEmpty, isTrue);
      }
    });

    test('isNetworkReady should return a boolean', () async {
      final isReady = await networkManager.isNetworkReady();
      expect(isReady, isA<bool>());
    });
  });
}
