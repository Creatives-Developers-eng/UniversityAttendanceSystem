import 'package:dio/dio.dart';
import '../auth/auth_state.dart';

/// Dio Network Auth Interceptor for Admin Web Dashboard
/// Automatically attaches Bearer Authorization token to outgoing API requests
/// and handles 401 Unauthorized responses by triggering admin session logout.
class WebAuthInterceptor extends Interceptor {
  final AdminAuthState authState;

  WebAuthInterceptor({AdminAuthState? authState})
      : authState = authState ?? AdminAuthState.instance;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 1. Set default JSON headers
    options.headers['Content-Type'] ??= 'application/json';
    options.headers['Accept'] ??= 'application/json';

    // 2. Attach Bearer token if session is authenticated
    if (authState.isAuthenticated && authState.authToken != null) {
      final token = authState.authToken!;
      if (!options.headers.containsKey('Authorization')) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    return super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Intercept 401 Unauthorized or expired JWT token responses
    if (err.response?.statusCode == 401) {
      // Clear invalid session state to trigger GoRouter redirection to /login
      if (authState.isAuthenticated) {
        authState.logout();
      }
    }

    return super.onError(err, handler);
  }
}
