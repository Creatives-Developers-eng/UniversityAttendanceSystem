import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:admin_web/app/routes/web_routes.dart';
import 'package:admin_web/app/routes/route_guards.dart';
import 'package:admin_web/core/auth/auth_state.dart';

void main() {
  group('WebRoutes Tests', () {
    test('getTitle returns correct Arabic title for given route path', () {
      expect(WebRoutes.getTitle(WebRoutes.dashboard), equals('نظرة عامة على النظام'));
      expect(WebRoutes.getTitle(WebRoutes.departments), equals('إدارة الأقسام الأكاديمية'));
      expect(WebRoutes.getTitle(WebRoutes.students), equals('إدارة الطلاب والشعب'));
      expect(WebRoutes.getTitle(WebRoutes.teachers), equals('إدارة الكادر التدريسي'));
      expect(WebRoutes.getTitle(WebRoutes.courses), equals('إدارة المقررات والشعب الأكاديمية'));
      expect(WebRoutes.getTitle(WebRoutes.reports), equals('التقارير العامة والإحصائيات'));
      expect(WebRoutes.getTitle(WebRoutes.auditLogs), equals('سجلات التدقيق وأمن النظام'));
    });

    test('getBreadcrumbs returns correct breadcrumb list for given route path', () {
      final dashboardCrumbs = WebRoutes.getBreadcrumbs(WebRoutes.dashboard);
      expect(dashboardCrumbs, equals(['الرئيسية', 'لوحة العمادة', 'نظرة عامة']));

      final departmentsCrumbs = WebRoutes.getBreadcrumbs(WebRoutes.departments);
      expect(departmentsCrumbs, equals(['الرئيسية', 'الهيكل الأكاديمي', 'الأقسام الأكاديمية']));
    });

    test('getSelectedIndex returns correct sidebar index for given route path', () {
      expect(WebRoutes.getSelectedIndex(WebRoutes.dashboard), equals(0));
      expect(WebRoutes.getSelectedIndex(WebRoutes.departments), equals(1));
      expect(WebRoutes.getSelectedIndex(WebRoutes.students), equals(2));
      expect(WebRoutes.getSelectedIndex(WebRoutes.teachers), equals(3));
      expect(WebRoutes.getSelectedIndex(WebRoutes.courses), equals(4));
      expect(WebRoutes.getSelectedIndex(WebRoutes.reports), equals(5));
      expect(WebRoutes.getSelectedIndex(WebRoutes.auditLogs), equals(6));
    });

    test('getRouteFromIndex returns correct path string for given index', () {
      expect(WebRoutes.getRouteFromIndex(0), equals(WebRoutes.dashboard));
      expect(WebRoutes.getRouteFromIndex(1), equals(WebRoutes.departments));
      expect(WebRoutes.getRouteFromIndex(2), equals(WebRoutes.students));
      expect(WebRoutes.getRouteFromIndex(3), equals(WebRoutes.teachers));
      expect(WebRoutes.getRouteFromIndex(4), equals(WebRoutes.courses));
      expect(WebRoutes.getRouteFromIndex(5), equals(WebRoutes.reports));
      expect(WebRoutes.getRouteFromIndex(6), equals(WebRoutes.auditLogs));
    });
  });

  group('AdminAuthGuard & AuthState Tests', () {
    late AdminAuthState authState;
    late AdminAuthGuard guard;

    setUp(() {
      authState = AdminAuthState();
      authState.logout();
      guard = AdminAuthGuard(authState: authState);
    });

    test('AdminAuthState defaults to unauthenticated', () {
      expect(authState.isAuthenticated, isFalse);
    });

    test('AdminAuthState login sets authentication state to true', () {
      authState.login(token: 'test_token');
      expect(authState.isAuthenticated, isTrue);
      expect(authState.authToken, equals('test_token'));
    });

    test('AdminAuthState logout resets authentication state to false', () {
      authState.login(token: 'test_token');
      authState.logout();
      expect(authState.isAuthenticated, isFalse);
      expect(authState.authToken, isNull);
    });

    test('AdminAuthGuard holds assigned authState reference', () {
      expect(guard.authState, equals(authState));
    });
  });
}
