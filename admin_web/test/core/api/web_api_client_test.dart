import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:admin_web/core/api/api_endpoints.dart';
import 'package:admin_web/core/api/web_api_client.dart';
import 'package:admin_web/core/api/web_auth_interceptor.dart';
import 'package:admin_web/core/auth/auth_state.dart';

void main() {
  group('ApiEndpoints Tests', () {
    test('baseUrl matches central NestJS API /api/v1 specification', () {
      expect(ApiEndpoints.baseUrl, equals('http://localhost:3000/api/v1'));
    });

    test('Authentication endpoints are formatted correctly', () {
      expect(ApiEndpoints.login, equals('/auth/login'));
      expect(ApiEndpoints.refresh, equals('/auth/refresh'));
      expect(ApiEndpoints.logout, equals('/auth/logout'));
    });

    test('Dynamic route helpers produce correct path URIs', () {
      expect(ApiEndpoints.departmentDetails('dept_123'), equals('/departments/dept_123'));
      expect(ApiEndpoints.academicYearDetails('yr_2026'), equals('/academic-years/yr_2026'));
      expect(ApiEndpoints.studentDetails('std_456'), equals('/students/std_456'));
      expect(ApiEndpoints.studentImages('std_456'), equals('/students/std_456/images'));
      expect(ApiEndpoints.sessionDetails('sess_789'), equals('/sessions/sess_789'));
      expect(ApiEndpoints.approveManualAttendance('req_1'), equals('/attendance/manual-approvals/req_1/approve'));
      expect(ApiEndpoints.rejectManualAttendance('req_1'), equals('/attendance/manual-approvals/req_1/reject'));
    });
  });

  group('ApiException Tests', () {
    test('ApiException.fromDioException handles timeout errors correctly', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionTimeout,
      );
      final apiException = ApiException.fromDioException(error);
      expect(apiException.message, contains('انتهت مهلة الاتصال'));
    });

    test('ApiException.fromDioException handles 401 Unauthorized status', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
        ),
      );
      final apiException = ApiException.fromDioException(error);
      expect(apiException.statusCode, equals(401));
      expect(apiException.message, contains('انتهت صلاحية الجلسة'));
    });

    test('ApiException.fromDioException handles 403 Forbidden status', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 403,
        ),
      );
      final apiException = ApiException.fromDioException(error);
      expect(apiException.statusCode, equals(403));
      expect(apiException.message, contains('الصلاحيات الكافية'));
    });

    test('ApiException.fromDioException handles 500 Internal Server Error status', () {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 500,
        ),
      );
      final apiException = ApiException.fromDioException(error);
      expect(apiException.statusCode, equals(500));
      expect(apiException.message, contains('حدث خطأ داخلي في الخادم'));
    });
  });

  group('WebAuthInterceptor Tests', () {
    late AdminAuthState authState;
    late WebAuthInterceptor interceptor;

    setUp(() {
      authState = AdminAuthState();
      authState.logout();
      interceptor = WebAuthInterceptor(authState: authState);
    });

    test('WebAuthInterceptor attaches Authorization header when authenticated', () {
      authState.login(token: 'mock_jwt_access_token');
      final options = RequestOptions(path: '/test');
      final handler = _MockRequestInterceptorHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Authorization'], equals('Bearer mock_jwt_access_token'));
      expect(options.headers['Content-Type'], equals('application/json'));
    });

    test('WebAuthInterceptor triggers logout on 401 error', () {
      authState.login(token: 'expired_jwt_token');
      expect(authState.isAuthenticated, isTrue);

      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 401,
        ),
      );
      final handler = _MockErrorInterceptorHandler();

      interceptor.onError(error, handler);

      expect(authState.isAuthenticated, isFalse);
    });
  });

  group('WebApiClient Instantiation Tests', () {
    test('WebApiClient initializes Dio with correct default options', () {
      final client = WebApiClient();
      expect(client.dio.options.baseUrl, equals(ApiEndpoints.baseUrl));
      expect(client.dio.options.connectTimeout, equals(const Duration(seconds: 10)));
      expect(client.dio.options.receiveTimeout, equals(const Duration(seconds: 15)));
    });
  });
}

class _MockRequestInterceptorHandler extends RequestInterceptorHandler {
  @override
  void next(RequestOptions requestOptions) {}
}

class _MockErrorInterceptorHandler extends ErrorInterceptorHandler {
  @override
  void next(DioException err) {}
}
