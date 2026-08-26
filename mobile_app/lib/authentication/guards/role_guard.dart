import '../../app/routes.dart';
import '../models/user_role.dart';
import '../models/user_session.dart';

/// Role and Access Control Guard for App Navigation
class RoleGuard {
  const RoleGuard._();

  /// Resolve the primary dashboard route for a specific user role
  static String getHomeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.student:
        return AppRoutes.studentHome;
      case UserRole.delegate:
        return AppRoutes.delegateHome;
      case UserRole.practicalTeacher:
        return AppRoutes.practicalTeacherHome;
      case UserRole.theoreticalTeacher:
        return AppRoutes.theoreticalTeacherHome;
      case UserRole.admin:
        return AppRoutes.activation;
    }
  }

  /// Determine the initial landing route based on active device session
  static String getInitialRoute(UserSession? session) {
    if (session == null || !session.isBound) {
      return AppRoutes.activation;
    }
    return getHomeRouteForRole(session.role);
  }

  /// Verify if a user with a given role has permission to access a specific route
  static bool canAccessRoute(UserRole? role, String routeName) {
    // Public routes accessible without binding
    if (routeName == AppRoutes.initial || routeName == AppRoutes.activation) {
      return true;
    }

    if (role == null) {
      return false;
    }

    switch (routeName) {
      case AppRoutes.studentHome:
      case AppRoutes.studentScan:
      case AppRoutes.studentHistory:
        return role == UserRole.student;

      case AppRoutes.delegateHome:
      case AppRoutes.delegateSession:
        return role == UserRole.delegate;

      case AppRoutes.practicalTeacherHome:
        return role == UserRole.practicalTeacher;

      case AppRoutes.theoreticalTeacherHome:
        return role == UserRole.theoreticalTeacher;

      case AppRoutes.manualAttendance:
        return role == UserRole.practicalTeacher || role == UserRole.theoreticalTeacher;

      case AppRoutes.profile:
        return true;

      default:
        return false;
    }
  }
}
