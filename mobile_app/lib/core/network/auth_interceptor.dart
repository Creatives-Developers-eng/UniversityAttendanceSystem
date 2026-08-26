import 'dart:async';
import '../storage/app_storage.dart';

/// Request and Response interceptor for JWT Authentication & Auto Token Refresh
class AuthInterceptor {
  final AppStorage _storage;

  AuthInterceptor({AppStorage? storage}) : _storage = storage ?? AppStorage();

  /// Intercept and modify outgoing request headers
  Future<Map<String, String>> interceptRequestHeaders(Map<String, String>? existingHeaders) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (existingHeaders != null) {
      headers.addAll(existingHeaders);
    }

    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty && !headers.containsKey('Authorization')) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  /// Handle 401 Unauthorized errors and attempt to refresh the JWT Access Token
  Future<bool> handleUnauthorizedResponse({
    required Future<String?> Function(String refreshToken) refreshCall,
  }) async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await _storage.clearUserSession();
      return false;
    }

    try {
      final newAccessToken = await refreshCall(refreshToken);
      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        await _storage.saveTokens(
          accessToken: newAccessToken,
          refreshToken: refreshToken,
        );
        return true;
      }
    } catch (_) {
      await _storage.clearUserSession();
    }

    return false;
  }
}
