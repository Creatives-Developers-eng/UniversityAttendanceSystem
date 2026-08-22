import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../../../lib/local_server/server/local_http_server.dart';
import '../../../lib/local_server/port/port_manager.dart';

void main() {
  group('LocalHttpServer Tests', () {
    late LocalHttpServer server;
    late PortManager portManager;

    setUp(() {
      server = LocalHttpServer();
      portManager = PortManager();
    });

    tearDown(() async {
      await server.stop();
    });

    test('Server starts and stops correctly', () async {
      expect(server.isRunning, isFalse);
      
      final port = await portManager.allocatePort();
      await server.start(address: InternetAddress.loopbackIPv4, port: port);
      
      expect(server.isRunning, isTrue);
      expect(server.port, port);
      
      await server.stop();
      expect(server.isRunning, isFalse);
      expect(server.port, isNull);
    });

    test('Server responds to health check', () async {
      final port = await portManager.allocatePort();
      await server.start(address: InternetAddress.loopbackIPv4, port: port);

      final client = HttpClient();
      final request = await client.get(InternetAddress.loopbackIPv4.host, port, '/local/v1/health');
      final response = await request.close();
      
      expect(response.statusCode, HttpStatus.ok);
      
      final responseBody = await response.transform(utf8.decoder).join();
      expect(responseBody, contains('"status": "OK"'));
      
      client.close();
    });

    test('Server responds to attendance POST', () async {
      final port = await portManager.allocatePort();
      await server.start(address: InternetAddress.loopbackIPv4, port: port);

      final client = HttpClient();
      final request = await client.post(InternetAddress.loopbackIPv4.host, port, '/local/v1/attendance');
      final response = await request.close();
      
      expect(response.statusCode, HttpStatus.ok);
      
      final responseBody = await response.transform(utf8.decoder).join();
      expect(responseBody, contains('"status": "RECEIVED"'));
      
      client.close();
    });

    test('Server returns 404 for unknown endpoints', () async {
      final port = await portManager.allocatePort();
      await server.start(address: InternetAddress.loopbackIPv4, port: port);

      final client = HttpClient();
      final request = await client.get(InternetAddress.loopbackIPv4.host, port, '/unknown/path');
      final response = await request.close();
      
      expect(response.statusCode, HttpStatus.notFound);
      client.close();
    });
  });
}
