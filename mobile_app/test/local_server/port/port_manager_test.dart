import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/port/port_manager.dart';

void main() {
  group('PortManager Tests', () {
    late PortManager portManager;

    setUp(() {
      portManager = PortManager();
    });

    test('allocatePort returns a valid port within range', () async {
      final port = await portManager.allocatePort();
      expect(port, greaterThanOrEqualTo(8080));
      expect(port, lessThanOrEqualTo(8090));
    });

    test('allocatePort throws PortAllocationException when range is invalid', () async {
      expect(
        () => portManager.allocatePort(preferredPort: 8090, maxFallback: 8080),
        throwsA(isA<PortAllocationException>()),
      );
    });

    test('allocatePort skips occupied ports', () async {
      // Intentionally block port 8080 to test fallback
      final socket = await ServerSocket.bind(InternetAddress.anyIPv4, 8080);
      
      final port = await portManager.allocatePort(preferredPort: 8080, maxFallback: 8085);
      
      // Should allocate 8081 or higher since 8080 is blocked
      expect(port, greaterThanOrEqualTo(8081));
      expect(port, lessThanOrEqualTo(8085));
      
      await socket.close();
    });
  });
}
