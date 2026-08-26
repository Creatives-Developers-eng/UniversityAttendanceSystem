import 'package:dio/dio.dart';

/// Callback type when a 401 Unauthorized status is intercepted
typedef OnUnauthorizedCallback = void Function();

/// WebAuthInterceptor: Injects Bearer token and intercepts 401 Unauthorized responses
class WebAuthInterceptor extends Interceptor {
  String? _authToken;
  final OnUnauthorizedCallback? onUnauthorized;

  WebAuthInterceptor({
    String? initialToken,
    this.onUnauthorized,
  }) : _authToken = initialToken;

  /// Sets or updates the active auth token
  void setToken(String? token) {
    _authToken = token;
  }

  /// Clears the auth token on logout
  void clearToken() {
    _authToken = null;
  }

  /// Current active token
  String? get currentToken => _authToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add default JSON headers
    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    // Inject Bearer token if available and not already set
    if (_authToken != null && _authToken!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $_authToken';
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Intercept 401 Unauthorized errors
    if (err.response?.statusCode == 401) {
      clearToken();
      onUnauthorized?.call();
    }

    super.onError(err, handler);
  }
}
