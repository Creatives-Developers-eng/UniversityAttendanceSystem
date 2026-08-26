import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/local_server/server/http_router.dart';
import 'package:mobile_app/local_server/server/local_http_server.dart';

void main() {
  group('Task 03: Embedded HTTP Server & Router Tests', () {
    late LocalHttpServer server;
    late HttpClient client;

    setUp(() {
      server = LocalHttpServer();
      client = HttpClient();
    });

    tearDown(() async {
      await server.stop(force: true);
      client.close(force: true);
    });

    test('HttpRouter route registration and CORS headers', () async {
      final router = HttpRouter();
      bool called = false;

      router.get('/test', (req, body) async {
        called = true;
        await HttpRouter.sendJson(req, HttpStatus.ok, {'message': 'success'});
      });

      // Start on loopback
      final localServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      localServer.listen(router.handle);

      final req = await client.getUrl(Uri.parse('http://127.0.0.1:${localServer.port}/test'));
      final res = await req.close();
      final body = await utf8.decoder.bind(res).join();

      expect(res.statusCode, HttpStatus.ok);
      expect(res.headers.value('access-control-allow-origin'), '*');
      expect(jsonDecode(body)['message'], 'success');
      expect(called, isTrue);

      await localServer.close(force: true);
    });

    test('HttpRouter returns 404 for unknown routes and 405 for wrong HTTP methods', () async {
      final router = HttpRouter();
      router.post('/login', (req, body) async {
        await HttpRouter.sendJson(req, HttpStatus.ok, {'ok': true});
      });

      final localServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      localServer.listen(router.handle);

      // 1. Unknown route (404)
      final req404 = await client.getUrl(Uri.parse('http://127.0.0.1:${localServer.port}/not-found'));
      final res404 = await req404.close();
      expect(res404.statusCode, HttpStatus.notFound);

      // 2. Wrong method (GET instead of POST -> 405)
      final req405 = await client.getUrl(Uri.parse('http://127.0.0.1:${localServer.port}/login'));
      final res405 = await req405.close();
      expect(res405.statusCode, HttpStatus.methodNotAllowed);

      await localServer.close(force: true);
    });

    test('LocalHttpServer starts, handles health check, status, and shuts down gracefully', () async {
      server.setSessionContext(sessionId: 'session-xyz-123', mode: 'dynamic_qr');
      final boundPort = await server.start(address: '127.0.0.1');

      expect(server.isListening, isTrue);
      expect(server.port, boundPort);
      expect(server.activeSessionId, 'session-xyz-123');

      // 1. Health check
      final healthReq = await client.getUrl(Uri.parse('http://127.0.0.1:$boundPort/local/v1/health'));
      final healthRes = await healthReq.close();
      final healthBody = jsonDecode(await utf8.decoder.bind(healthRes).join());

      expect(healthRes.statusCode, HttpStatus.ok);
      expect(healthBody['status'], 'ONLINE');
      expect(healthBody['session_id'], 'session-xyz-123');
      expect(healthBody['mode'], 'dynamic_qr');

      // 2. Server status
      final statusReq = await client.getUrl(Uri.parse('http://127.0.0.1:$boundPort/local/v1/status'));
      final statusRes = await statusReq.close();
      final statusBody = jsonDecode(await utf8.decoder.bind(statusRes).join());

      expect(statusRes.statusCode, HttpStatus.ok);
      expect(statusBody['is_listening'], isTrue);
      expect(statusBody['bound_port'], boundPort);

      // 3. Graceful shutdown
      await server.stop();
      expect(server.isListening, isFalse);
      expect(server.port, isNull);
    });

    test('LocalHttpServer processes attendance submission and custom handler', () async {
      Map<String, dynamic>? receivedBody;

      server.setAttendanceHandler((req, body) async {
        receivedBody = body;
        await HttpRouter.sendJson(
          req,
          HttpStatus.ok,
          {
            'status': 'SUCCESS',
            'request_id': body?['request_id'],
            'request_state': 'Accepted',
            'custom_handled': true,
          },
        );
      });

      final port = await server.start(address: '127.0.0.1');

      final attendancePayload = {
        'request_id': 'req-uuid-999',
        'session_id': 'sess-uuid-888',
        'student_id': 'student-uuid-777',
        'device_identifier': 'device-fingerprint-abc',
        'nonce': 'random-nonce-123',
        'timestamp': 1770854400000,
        'attendance_method': 'QR',
      };

      final postReq = await client.postUrl(Uri.parse('http://127.0.0.1:$port/local/v1/attendance'));
      postReq.headers.contentType = ContentType.json;
      postReq.write(jsonEncode(attendancePayload));

      final postRes = await postReq.close();
      final postBody = jsonDecode(await utf8.decoder.bind(postRes).join());

      expect(postRes.statusCode, HttpStatus.ok);
      expect(postBody['status'], 'SUCCESS');
      expect(postBody['custom_handled'], isTrue);
      expect(receivedBody?['request_id'], 'req-uuid-999');
      expect(receivedBody?['student_id'], 'student-uuid-777');
    });
  });
}
