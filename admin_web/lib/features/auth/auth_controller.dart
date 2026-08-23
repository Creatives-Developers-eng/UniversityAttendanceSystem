import 'package:flutter/foundation.dart';
import '../../core/api/api_endpoints.dart';
import '../../core/api/web_api_client.dart';
import '../../core/auth/auth_state.dart';

/// Controller for Admin Authentication and Session Guard
/// Handles login API calls, token persistence, and logout session cleanup
class AuthController extends ChangeNotifier {
  final WebApiClient apiClient;
  final AdminAuthState authState;

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  AuthController({
    WebApiClient? apiClient,
    AdminAuthState? authState,
  })  : apiClient = apiClient ?? WebApiClient(),
        authState = authState ?? AdminAuthState.instance;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  bool get isAuthenticated => authState.isAuthenticated;

  /// Clears active error and success messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Executes admin login request against NestJS POST /api/v1/auth/login endpoint
  Future<bool> login({
    required String username,
    required String password,
    bool isDemoMode = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      if (isDemoMode) {
        // Mock delay for quick demo login
        await Future.delayed(const Duration(milliseconds: 600));
        authState.login(
          token: 'mock_jwt_admin_demo_token',
          name: username.isNotEmpty ? username : 'مشعل الحاج',
          email: 'admin@university.edu.ye',
          role: 'مسؤول العمادة المركزية',
        );
        _isLoading = false;
        _successMessage = 'تم تسجيل الدخول بنجاح';
        notifyListeners();
        return true;
      }

      final response = await apiClient.post(
        ApiEndpoints.login,
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        final token = data['access_token'] ?? data['token'] ?? 'valid_jwt_token';
        final userRole = data['role'] ?? 'ADMIN';
        final adminName = data['username'] ?? data['full_name'] ?? username;

        authState.login(
          token: token,
          name: adminName,
          role: userRole,
        );

        _isLoading = false;
        _successMessage = 'تم تسجيل الدخول بنجاح';
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        _errorMessage = 'فشل تسجيل الدخول، يرجى التأكد من البيانات';
        notifyListeners();
        return false;
      }
    } on ApiException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'حدث خطأ غير متوقع، يرجى إعادة المحاولة';
      notifyListeners();
      return false;
    }
  }

  /// Executes admin logout and invalidates current JWT session
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await apiClient.post(ApiEndpoints.logout);
    } catch (_) {
      // Ignore network errors during logout to guarantee client session cleanup
    } finally {
      authState.logout();
      _isLoading = false;
      _errorMessage = null;
      _successMessage = null;
      notifyListeners();
    }
  }

  /// Refreshes expired JWT token using POST /api/v1/auth/refresh
  Future<bool> refreshToken(String refreshToken) async {
    try {
      final response = await apiClient.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        final newToken = data['access_token'];
        if (newToken != null) {
          authState.login(token: newToken);
          return true;
        }
      }
      return false;
    } catch (e) {
      authState.logout();
      return false;
    }
  }
}
