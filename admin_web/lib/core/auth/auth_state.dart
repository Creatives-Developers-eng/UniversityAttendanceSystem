import 'package:flutter/foundation.dart';

/// Central Admin Authentication State Manager
/// Handles Session Token, Admin Profile Info, and Authentication Status
class AdminAuthState extends ChangeNotifier {
  static final AdminAuthState instance = AdminAuthState._internal();

  AdminAuthState._internal();

  factory AdminAuthState() => instance;

  bool _isAuthenticated = false;
  String? _authToken;
  String _adminName = 'مشعل الحاج';
  String _adminEmail = 'mishal@university.edu.ye';
  String _adminRole = 'مسؤول العمادة المركزية';

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  String? get authToken => _authToken;
  String get adminName => _adminName;
  String get adminEmail => _adminEmail;
  String get adminRole => _adminRole;

  /// Simulates or executes admin login
  void login({required String token, String? name, String? email, String? role}) {
    _isAuthenticated = true;
    _authToken = token;
    if (name != null) _adminName = name;
    if (email != null) _adminEmail = email;
    if (role != null) _adminRole = role;
    notifyListeners();
  }

  /// Logs out the current admin session
  void logout() {
    _isAuthenticated = false;
    _authToken = null;
    notifyListeners();
  }

  /// Sets authenticated status directly (useful for tests and initialization)
  void setAuthenticatedStatus(bool status) {
    _isAuthenticated = status;
    notifyListeners();
  }
}
