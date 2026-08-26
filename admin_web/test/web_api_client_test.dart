import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/core/api/api_endpoints.dart';
import 'package:admin_web/core/api/web_auth_interceptor.dart';
import 'package:admin_web/core/api/web_api_client.dart';

/// Mock HttpAdapter for testing Dio requests and responses
class MockHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  MockHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Task 03: Web REST API Client Automated Test Suite
void main() {
  group('Task 03: Web REST API Client Tests', () {
    test('ApiEndpoints constants match API_SPECIFICATION.md and v1 prefix', () {
      expect(ApiEndpoints.apiVersionPrefix, '/api/v1');
      expect(ApiEndpoints.authAdminLogin, '/api/v1/auth/admin/login');
      expect(ApiEndpoints.departments, '/api/v1/departments');
      expect(ApiEndpoints.academicYears, '/api/v1/academic-years');
      expect(ApiEndpoints.semesters, '/api/v1/semesters');
      expect(ApiEndpoints.courses, '/api/v1/courses');
      expect(ApiEndpoints.sections, '/api/v1/sections');
      expect(ApiEndpoints.students, '/api/v1/students');
      expect(ApiEndpoints.teachers, '/api/v1/teachers');
      expect(ApiEndpoints.delegates, '/api/v1/delegates');
      expect(ApiEndpoints.activationCodes, '/api/v1/activation-codes');
      expect(ApiEndpoints.enrollments, '/api/v1/enrollments');
      expect(ApiEndpoints.sessions, '/api/v1/sessions');
      expect(ApiEndpoints.dashboardMetrics, '/api/v1/dashboard/metrics');
      expect(ApiEndpoints.reports, '/api/v1/reports');
      expect(ApiEndpoints.auditLogs, '/api/v1/audit/logs');
      expect(ApiEndpoints.rolesPermissions, '/api/v1/roles-permissions');
    });

    test('ApiException correctly maps HTTP error status codes to Arabic messages', () {
      // 400 Bad Request
      final err400 = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 400),
      );
      final apiEx400 = ApiException.fromDioException(err400);
      expect(apiEx400.statusCode, 400);
      expect(apiEx400.message.contains('بيانات'), isTrue);

      // 401 Unauthorized
      final err401 = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 401),
      );
      final apiEx401 = ApiException.fromDioException(err401);
      expect(apiEx401.statusCode, 401);
      expect(apiEx401.message.contains('الجلسة'), isTrue);

      // 403 Forbidden
      final err403 = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 403),
      );
      final apiEx403 = ApiException.fromDioException(err403);
      expect(apiEx403.statusCode, 403);
      expect(apiEx403.message.contains('الصلاحية'), isTrue);

      // 404 Not Found
      final err404 = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(requestOptions: RequestOptions(path: '/test'), statusCode: 404),
      );
      final apiEx404 = ApiException.fromDioException(err404);
      expect(apiEx404.statusCode, 404);
      expect(apiEx404.message.contains('غير موجود'), isTrue);

      // Custom server message takes priority
      final customErr = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 422,
          data: {'message': 'البريد الإلكتروني مسجل مسبقاً'},
        ),
      );
      final customApiEx = ApiException.fromDioException(customErr);
      expect(customApiEx.message, 'البريد الإلكتروني مسجل مسبقاً');
    });

    test('WebAuthInterceptor injects Bearer token and triggers onUnauthorized on 401', () async {
      bool unauthorizedCalled = false;
      final dio = Dio();
      final interceptor = WebAuthInterceptor(
        initialToken: 'test-admin-jwt-token',
        onUnauthorized: () {
          unauthorizedCalled = true;
        },
      );
      dio.interceptors.add(interceptor);

      dio.httpClientAdapter = MockHttpAdapter((options) async {
        // Assert token injection
        expect(options.headers['Authorization'], 'Bearer test-admin-jwt-token');
        expect(options.headers['Accept'], 'application/json');

        // Return 401 response
        final responseData = utf8.encode('{"message": "Unauthorized"}');
        return ResponseBody(
          Stream.value(Uint8List.fromList(responseData)),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      try {
        await dio.get('/api/v1/departments');
      } catch (_) {}

      expect(unauthorizedCalled, isTrue);
      expect(interceptor.currentToken, isNull);
    });

    test('WebApiClient manages auth token lifecycle and executes requests', () async {
      final client = WebApiClient();
      expect(client.authInterceptor.currentToken, isNull);

      client.setAuthToken('token-abc-123');
      expect(client.authInterceptor.currentToken, 'token-abc-123');

      client.dio.httpClientAdapter = MockHttpAdapter((options) async {
        final data = utf8.encode('{"success": true, "data": []}');
        return ResponseBody(
          Stream.value(Uint8List.fromList(data)),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final result = await client.get('/api/v1/departments');
      expect(result['success'], isTrue);

      client.clearAuthToken();
      expect(client.authInterceptor.currentToken, isNull);
    });

    test('Architecture Scope Audit: No prohibited imports in admin_web', () {
      final libDir = Directory('lib');
      final prohibitedImports = ['mobile_app/', 'backend/', 'local_server/'];

      final violations = <String>[];
      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          for (final line in content.split('\n')) {
            final trimmed = line.trim();
            if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
              for (final prohibited in prohibitedImports) {
                if (trimmed.contains(prohibited)) {
                  violations.add('${file.path}: $trimmed');
                }
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Prohibited imports found: $violations');
    });

    test('UI/UX Compliance: No emojis used as icons in UI source files', () {
      final emojiRegex = RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);
      final libDir = Directory('lib');
      final violations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');
          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            if (!line.trim().startsWith('//') && !line.trim().startsWith('/*') && !line.trim().startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                violations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Emojis found in source code: $violations');
    });
  });
}
