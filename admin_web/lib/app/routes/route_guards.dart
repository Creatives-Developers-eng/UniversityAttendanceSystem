import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_state.dart';

/// Route Guard for Admin Web Routing
/// Controls access to protected web routes based on session authentication state
class AdminAuthGuard {
  final AdminAuthState authState;

  AdminAuthGuard({AdminAuthState? authState})
      : authState = authState ?? AdminAuthState.instance;

  /// Redirect handler for GoRouter
  String? redirect(BuildContext context, GoRouterState state) {
    final bool isLoggingIn = state.matchedLocation == '/login';
    final bool isLoggedIn = authState.isAuthenticated;

    // 1. Unauthenticated user trying to access a protected route -> Redirect to /login
    if (!isLoggedIn && !isLoggingIn) {
      return '/login';
    }

    // 2. Authenticated user trying to access /login -> Redirect to /dashboard
    if (isLoggedIn && isLoggingIn) {
      return '/dashboard';
    }

    // 3. Allow normal navigation
    return null;
  }
}
