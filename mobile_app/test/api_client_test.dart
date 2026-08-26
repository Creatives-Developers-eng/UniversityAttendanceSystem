import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/network/api_client.dart';
import 'package:mobile_app/core/network/api_endpoints.dart';
import 'package:mobile_app/core/network/api_error.dart';
import 'package:mobile_app/core/network/auth_interceptor.dart';
import 'package:mobile_app/core/storage/app_storage.dart';

void main() {
  group('Task 04: REST API Client & Interceptors Tests', () {
    late ApiClient apiClient;
    late AppStorage storage;

    setUp(() async {
      storage = AppStorage();
      await storage.factoryReset();
      apiClient = ApiClient();
      apiClient.setCustomHandler(null);
    });

    test('ApiEndpoints Constants Integrity and Versioning', () {
      expect(ApiEndpoints.apiVersion, '/api/v1');
      expect(ApiEndpoints.login, '/api/v1/auth/login');
      expect(ApiEndpoints.refresh, '/api/v1/auth/refresh');
      expect(ApiEndpoints.logout, '/api/v1/auth/logout');
      expect(ApiEndpoints.users, '/api/v1/users');
      expect(ApiEndpoints.students, '/api/v1/students');
      expect(ApiEndpoints.teachers, '/api/v1/teachers');
      expect(ApiEndpoints.delegates, '/api/v1/delegates');
      expect(ApiEndpoints.deviceBind, '/api/v1/devices/bind');
      expect(ApiEndpoints.sessions, '/api/v1/sessions');
      expect(ApiEndpoints.syncBatch, '/api/v1/sync');
      expect(ApiEndpoints.attendanceReports, '/api/v1/reports/attendance');
    });

    test('ApiException HTTP status codes mapping to Arabic messages', () {
      final err400 = ApiException.fromStatusCode(400);
      expect(err400.statusCode, 400);
      expect(err400.errorType, ApiErrorType.badRequest);
      expect(err400.message.contains('غير صحيحة'), true);

      final err401 = ApiException.fromStatusCode(401);
      expect(err401.statusCode, 401);
      expect(err401.errorType, ApiErrorType.unauthorized);

      final err403 = ApiException.fromStatusCode(403);
      expect(err403.statusCode, 403);
      expect(err403.errorType, ApiErrorType.forbidden);

      final err404 = ApiException.fromStatusCode(404);
      expect(err404.statusCode, 404);
      expect(err404.errorType, ApiErrorType.notFound);

      final err409 = ApiException.fromStatusCode(409);
      expect(err409.statusCode, 409);
      expect(err409.errorType, ApiErrorType.conflict);

      final err500 = ApiException.fromStatusCode(500);
      expect(err500.statusCode, 500);
      expect(err500.errorType, ApiErrorType.serverError);

      final timeout = ApiException.timeout();
      expect(timeout.errorType, ApiErrorType.networkTimeout);

      final noNet = ApiException.noInternet();
      expect(noNet.errorType, ApiErrorType.noInternet);
    });

    test('AuthInterceptor injects Bearer token into headers', () async {
      final interceptor = AuthInterceptor();
      await storage.saveTokens(
        accessToken: 'valid_jwt_access_token',
        refreshToken: 'valid_jwt_refresh_token',
      );

      final headers = await interceptor.interceptRequestHeaders({
        'Custom-Header': '123',
      });

      expect(headers['Authorization'], 'Bearer valid_jwt_access_token');
      expect(headers['Content-Type'], 'application/json');
      expect(headers['Accept'], 'application/json');
      expect(headers['Custom-Header'], '123');
    });

    test('ApiClient executes GET and POST requests successfully', () async {
      apiClient.setCustomHandler((method, uri, headers, body) async {
        if (method == 'GET' && uri.path == '/api/v1/students') {
          return const ApiResponse<dynamic>(
            statusCode: 200,
            data: {
              'statusCode': 200,
              'data': [
                {'id': 'std-1', 'student_number': '44101'}
              ],
            },
          );
        }

        if (method == 'POST' && uri.path == '/api/v1/devices/bind') {
          return const ApiResponse<dynamic>(
            statusCode: 200,
            data: {
              'statusCode': 200,
              'message': 'Device bound successfully',
              'data': {'device_id': 'dev-1', 'device_state': 'Bound'},
            },
          );
        }

        return const ApiResponse<dynamic>(statusCode: 404, data: null);
      });

      // Test GET
      final getRes = await apiClient.get<Map<String, dynamic>>(ApiEndpoints.students);
      expect(getRes.isSuccess, true);
      expect(getRes.statusCode, 200);
      expect((getRes.data['data'] as List).isNotEmpty, true);

      // Test POST
      final postRes = await apiClient.post<Map<String, dynamic>>(
        ApiEndpoints.deviceBind,
        body: {'code': 'ACT-123456'},
      );
      expect(postRes.isSuccess, true);
      expect(postRes.data['message'], 'Device bound successfully');
    });

    test('ApiClient handles 401 Unauthorized with automatic Token Refresh', () async {
      await storage.saveTokens(
        accessToken: 'expired_access_token',
        refreshToken: 'valid_refresh_token',
      );

      int requestCount = 0;

      apiClient.setCustomHandler((method, uri, headers, body) async {
        if (uri.path == '/api/v1/auth/refresh') {
          return const ApiResponse<dynamic>(
            statusCode: 200,
            data: {
              'statusCode': 200,
              'data': {'access_token': 'newly_refreshed_access_token'},
            },
          );
        }

        if (uri.path == '/api/v1/sessions') {
          requestCount++;
          if (headers['Authorization'] == 'Bearer expired_access_token') {
            // First call fails with 401
            return const ApiResponse<dynamic>(
              statusCode: 401,
              data: {'message': 'Token expired'},
            );
          } else if (headers['Authorization'] == 'Bearer newly_refreshed_access_token') {
            // Retried call succeeds with new token
            return const ApiResponse<dynamic>(
              statusCode: 200,
              data: {'statusCode': 200, 'data': {'id': 'sess-100'}},
            );
          }
        }

        return const ApiResponse<dynamic>(statusCode: 404, data: null);
      });

      final res = await apiClient.get<Map<String, dynamic>>(ApiEndpoints.sessions);
      expect(res.isSuccess, true);
      expect(requestCount, 2); // 1st failed, refreshed, 2nd succeeded

      // Verify token updated in storage
      expect(await storage.getAccessToken(), 'newly_refreshed_access_token');
    });

    test('ApiClient throws typed ApiException on HTTP error status codes', () async {
      apiClient.setCustomHandler((method, uri, headers, body) async {
        return const ApiResponse<dynamic>(
          statusCode: 403,
          data: {'message': 'Forbidden access'},
        );
      });

      bool caught = false;
      try {
        await apiClient.get<dynamic>(ApiEndpoints.auditLogs);
      } on ApiException catch (e) {
        caught = true;
        expect(e.statusCode, 403);
        expect(e.errorType, ApiErrorType.forbidden);
      }
      expect(caught, true);
    });
  });
}
