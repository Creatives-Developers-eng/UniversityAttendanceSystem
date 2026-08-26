import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_server/port/port_manager.dart';

void main() {
  group('Task 02: Local Port Manager & Allocation Tests', () {
    test('PortManager allocates preferred port 8080 when available', () async {
      final manager = PortManager.custom(
        probeFunction: (port, address) async {
          return port == 8080;
        },
      );

      final is8080Available = await manager.isPortAvailable(8080);
      expect(is8080Available, isTrue);

      final allocatedPort = await manager.findAvailablePort(preferredPort: 8080);
      expect(allocatedPort, 8080);
    });

    test('PortManager falls back to 8081..8090 when 8080 is occupied', () async {
      // 8080 is busy, 8081 is busy, 8082 is open
      final manager = PortManager.custom(
        probeFunction: (port, address) async {
          if (port == 8080 || port == 8081) return false;
          return true;
        },
      );

      final is8080Available = await manager.isPortAvailable(8080);
      expect(is8080Available, isFalse);

      final allocatedPort = await manager.findAvailablePort(
        preferredPort: 8080,
        minPort: 8080,
        maxPort: 8090,
      );

      expect(allocatedPort, 8082);
    });

    test('PortManager throws PortAllocationException when all ports in range are occupied', () async {
      final manager = PortManager.custom(
        probeFunction: (port, address) async {
          return false; // All ports busy
        },
      );

      expect(
        () async => await manager.findAvailablePort(
          preferredPort: 8080,
          minPort: 8080,
          maxPort: 8085,
        ),
        throwsA(isA<PortAllocationException>()),
      );
    });

    test('PortManager scans and lists all open ports in range', () async {
      final manager = PortManager.custom(
        probeFunction: (port, address) async {
          return port % 2 == 0; // Even ports are open (8080, 8082, 8084)
        },
      );

      final openPorts = await manager.scanAvailablePorts(
        startPort: 8080,
        endPort: 8085,
      );

      expect(openPorts, [8080, 8082, 8084]);
    });

    test('PortManager rejects invalid port ranges (< 1024 or > 65535)', () async {
      final manager = PortManager();

      expect(await manager.isPortAvailable(80), isFalse);
      expect(await manager.isPortAvailable(70000), isFalse);
    });
  });
}
