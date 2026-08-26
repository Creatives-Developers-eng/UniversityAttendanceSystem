import 'web_routes.dart';

/// AdminAuthGuard: Route protection, session verification, and redirect resolver
class AdminAuthGuard {
  /// Public routes accessible without authentication
  static const List<String> publicRoutes = [
    WebRoutes.login,
  ];

  /// Checks if a user is permitted to access a given target route
  static bool canAccess({
    required String targetRoute,
    required bool isAuthenticated,
    List<String>? userPermissions,
  }) {
    // Public routes are always accessible
    if (publicRoutes.contains(targetRoute)) {
      return true;
    }

    // Protected routes require active authentication
    if (!isAuthenticated) {
      return false;
    }

    // Check specific route permissions if specified
    final meta = WebRoutes.routeMetadataMap[targetRoute];
    if (meta?.requiredPermission != null && userPermissions != null) {
      return userPermissions.contains(meta!.requiredPermission);
    }

    return true;
  }

  /// Resolves the destination route based on current authentication state
  static String resolveRedirect({
    required String targetRoute,
    required bool isAuthenticated,
    List<String>? userPermissions,
  }) {
    // If not authenticated and trying to access protected route -> redirect to login
    if (!isAuthenticated && !publicRoutes.contains(targetRoute)) {
      return WebRoutes.login;
    }

    // If already authenticated and trying to access login -> redirect to dashboard
    if (isAuthenticated && targetRoute == WebRoutes.login) {
      return WebRoutes.dashboard;
    }

    // If authenticated but lacks permission -> fallback to dashboard
    if (isAuthenticated &&
        !canAccess(
          targetRoute: targetRoute,
          isAuthenticated: isAuthenticated,
          userPermissions: userPermissions,
        )) {
      return WebRoutes.dashboard;
    }

    return targetRoute;
  }
}
