import 'dart:async';
import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import 'api_error.dart';
import 'auth_interceptor.dart';
import '../storage/app_storage.dart';

/// Represents a raw HTTP Response
class ApiResponse<T> {
  final int statusCode;
  final T data;
  final Map<String, String> headers;

  const ApiResponse({
    required this.statusCode,
    required this.data,
    this.headers = const {},
  });

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

/// Type signature for custom network transport adapter (enables test mocks)
typedef HttpHandler = Future<ApiResponse<dynamic>> Function(
  String method,
  Uri uri,
  Map<String, String> headers,
  dynamic body,
);

/// Centralized REST API Client for Flutter Mobile connecting to real NestJS Backend
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient({String? baseUrl, AppStorage? storage}) {
    if (baseUrl != null) _instance._baseUrl = baseUrl;
    return _instance;
  }

  ApiClient._internal()
      : _baseUrl = ApiEndpoints.defaultBaseUrl,
        _authInterceptor = AuthInterceptor(),
        _dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ));

  String _baseUrl;
  final AuthInterceptor _authInterceptor;
  final Dio _dio;
  HttpHandler? _customHandler;

  String get baseUrl => _baseUrl;

  /// Set base URL dynamically (e.g. for Wi-Fi IP or emulator)
  void setBaseUrl(String url) {
    _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  /// Inject custom transport handler for testing or local simulation
  void setCustomHandler(HttpHandler? handler) {
    _customHandler = handler;
  }

  /// Build complete URI with query parameters
  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final fullUrl = '$_baseUrl$cleanPath';
    final uri = Uri.parse(fullUrl);

    if (queryParameters != null && queryParameters.isNotEmpty) {
      final stringParams = queryParameters.map((key, value) => MapEntry(key, value.toString()));
      return uri.replace(queryParameters: stringParams);
    }
    return uri;
  }

  /// Execute an HTTP request with automatic token injection and error mapping
  Future<ApiResponse<T>> _request<T>({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final effectiveHeaders = await _authInterceptor.interceptRequestHeaders(headers);

    try {
      ApiResponse<dynamic> response;

      if (_customHandler != null) {
        response = await _customHandler!(method, uri, effectiveHeaders, body);
      } else {
        // Execute REAL network request via Dio
        final options = Options(
          method: method,
          headers: effectiveHeaders,
          validateStatus: (status) => true, // Don't throw on error status codes
        );

        final dioResponse = await _dio.requestUri<dynamic>(
          uri,
          data: body,
          options: options,
        );

        final responseHeaders = <String, String>{};
        dioResponse.headers.forEach((key, values) {
          responseHeaders[key] = values.join(';');
        });

        response = ApiResponse<dynamic>(
          statusCode: dioResponse.statusCode ?? 500,
          data: dioResponse.data,
          headers: responseHeaders,
        );
      }

      // Handle 401 Unauthorized with token refresh retry
      if (response.statusCode == 401) {
        final refreshed = await _authInterceptor.handleUnauthorizedResponse(
          refreshCall: (refreshToken) async {
            final refreshUri = _buildUri(ApiEndpoints.refresh);
            if (_customHandler != null) {
              final refreshRes = await _customHandler!(
                'POST',
                refreshUri,
                {'Content-Type': 'application/json'},
                {'refresh_token': refreshToken},
              );
              if (refreshRes.isSuccess && refreshRes.data is Map) {
                final map = refreshRes.data as Map<String, dynamic>;
                return map['data']?['access_token'] as String?;
              }
            } else {
              final refreshRes = await _dio.postUri<dynamic>(
                refreshUri,
                data: {'refresh_token': refreshToken},
                options: Options(headers: {'Content-Type': 'application/json'}),
              );
              if (refreshRes.statusCode == 200 && refreshRes.data is Map) {
                final map = refreshRes.data as Map<String, dynamic>;
                return map['data']?['access_token'] as String?;
              }
            }
            return null;
          },
        );

        if (refreshed) {
          // Retry request once with new token
          final retryHeaders = await _authInterceptor.interceptRequestHeaders(headers);
          if (_customHandler != null) {
            response = await _customHandler!(method, uri, retryHeaders, body);
          } else {
            final retryRes = await _dio.requestUri<dynamic>(
              uri,
              data: body,
              options: Options(method: method, headers: retryHeaders),
            );
            response = ApiResponse<dynamic>(
              statusCode: retryRes.statusCode ?? 500,
              data: retryRes.data,
            );
          }
        } else {
          throw ApiException.fromStatusCode(401);
        }
      }

      if (response.statusCode >= 400) {
        String? serverMsg;
        if (response.data is Map && (response.data as Map).containsKey('message')) {
          serverMsg = (response.data as Map)['message']?.toString();
        }
        throw ApiException.fromStatusCode(response.statusCode, serverMsg);
      }

      return ApiResponse<T>(
        statusCode: response.statusCode,
        data: response.data as T,
        headers: response.headers,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException catch (e) {
      throw ApiException.timeout(e.message);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      String? msg;
      if (e.response?.data is Map) {
        msg = (e.response!.data as Map)['message']?.toString();
      }
      throw ApiException.fromStatusCode(status, msg ?? e.message);
    } catch (e) {
      throw ApiException.fromStatusCode(null, e.toString());
    }
  }

  // ==========================================
  // Public HTTP Methods
  // ==========================================

  /// HTTP GET Request
  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _request<T>(
      method: 'GET',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
    );
  }

  /// HTTP POST Request
  Future<ApiResponse<T>> post<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _request<T>(
      method: 'POST',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      body: body,
    );
  }

  /// HTTP PATCH Request
  Future<ApiResponse<T>> patch<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _request<T>(
      method: 'PATCH',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      body: body,
    );
  }

  /// HTTP PUT Request
  Future<ApiResponse<T>> put<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _request<T>(
      method: 'PUT',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      body: body,
    );
  }

  /// HTTP DELETE Request
  Future<ApiResponse<T>> delete<T>(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) {
    return _request<T>(
      method: 'DELETE',
      path: path,
      queryParameters: queryParameters,
      headers: headers,
      body: body,
    );
  }
}
