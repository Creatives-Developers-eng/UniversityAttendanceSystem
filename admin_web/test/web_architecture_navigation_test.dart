import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/routes/web_routes.dart';
import 'package:admin_web/app/routes/route_guards.dart';

/// Task 02: Web Architecture & Navigation Routes Automated Test Suite
void main() {
  group('Task 02: Web Architecture & Navigation Routes Tests', () {
    test('WebRoutes contains all required route paths and metadata', () {
      expect(WebRoutes.login, '/login');
      expect(WebRoutes.dashboard, '/');
      expect(WebRoutes.departments, '/departments');
      expect(WebRoutes.academicYears, '/academic-years');
      expect(WebRoutes.semesters, '/semesters');
      expect(WebRoutes.courses, '/courses');
      expect(WebRoutes.sections, '/sections');
      expect(WebRoutes.students, '/students');
      expect(WebRoutes.teachers, '/teachers');
      expect(WebRoutes.delegates, '/delegates');
      expect(WebRoutes.activationCodes, '/activation-codes');
      expect(WebRoutes.enrollments, '/enrollments');
      expect(WebRoutes.teacherAssignments, '/teacher-assignments');
      expect(WebRoutes.delegateAssignments, '/delegate-assignments');
      expect(WebRoutes.sessions, '/sessions');
      expect(WebRoutes.attendance, '/attendance');
      expect(WebRoutes.manualApprovals, '/manual-approvals');
      expect(WebRoutes.reports, '/reports');
      expect(WebRoutes.auditLogs, '/audit-logs');
      expect(WebRoutes.permissions, '/permissions');

      expect(WebRoutes.allRoutes.length, greaterThanOrEqualTo(20));

      // Verify metadata mapping exists for routes
      for (final route in WebRoutes.allRoutes) {
        final meta = WebRoutes.routeMetadataMap[route];
        expect(meta, isNotNull, reason: 'Route $route missing metadata');
        expect(meta!.titleAr.isNotEmpty, isTrue);
        expect(meta.icon, isNotNull);
      }
    });

    test('Breadcrumbs builder generates valid navigation trails in Arabic', () {
      // 1. Dashboard breadcrumbs
      final dashTrail = WebRoutes.getBreadcrumbs(WebRoutes.dashboard);
      expect(dashTrail.length, 1);
      expect(dashTrail.first.label, 'الرئيسية');

      // 2. Departments breadcrumbs
      final deptTrail = WebRoutes.getBreadcrumbs(WebRoutes.departments);
      expect(deptTrail.length, 2);
      expect(deptTrail[0].label, 'الرئيسية');
      expect(deptTrail[1].label, 'إدارة الأقسام الأكاديمية');
      expect(deptTrail[1].route, WebRoutes.departments);

      // 3. Login breadcrumbs
      final loginTrail = WebRoutes.getBreadcrumbs(WebRoutes.login);
      expect(loginTrail.length, 1);
      expect(loginTrail.first.label, 'تسجيل الدخول');
    });

    test('AdminAuthGuard validates access rules correctly', () {
      // Public route (login) is always accessible
      expect(
        AdminAuthGuard.canAccess(
          targetRoute: WebRoutes.login,
          isAuthenticated: false,
        ),
        isTrue,
      );

      // Protected route (dashboard) blocked when unauthenticated
      expect(
        AdminAuthGuard.canAccess(
          targetRoute: WebRoutes.dashboard,
          isAuthenticated: false,
        ),
        isFalse,
      );

      // Protected route allowed when authenticated
      expect(
        AdminAuthGuard.canAccess(
          targetRoute: WebRoutes.departments,
          isAuthenticated: true,
        ),
        isTrue,
      );

      // Protected route with specific permission check
      expect(
        AdminAuthGuard.canAccess(
          targetRoute: WebRoutes.departments,
          isAuthenticated: true,
          userPermissions: ['VIEW_DASHBOARD'],
        ),
        isFalse,
      );

      expect(
        AdminAuthGuard.canAccess(
          targetRoute: WebRoutes.departments,
          isAuthenticated: true,
          userPermissions: ['MANAGE_DEPARTMENTS'],
        ),
        isTrue,
      );
    });

    test('AdminAuthGuard resolves redirects accurately', () {
      // 1. Unauthenticated trying to access departments -> redirect to /login
      final unauthRedirect = AdminAuthGuard.resolveRedirect(
        targetRoute: WebRoutes.departments,
        isAuthenticated: false,
      );
      expect(unauthRedirect, WebRoutes.login);

      // 2. Authenticated accessing /login -> redirect to /
      final authLoginRedirect = AdminAuthGuard.resolveRedirect(
        targetRoute: WebRoutes.login,
        isAuthenticated: true,
      );
      expect(authLoginRedirect, WebRoutes.dashboard);

      // 3. Authenticated accessing /courses -> stay on /courses
      final validRedirect = AdminAuthGuard.resolveRedirect(
        targetRoute: WebRoutes.courses,
        isAuthenticated: true,
      );
      expect(validRedirect, WebRoutes.courses);
    });

    test('Architecture Scope Audit: No prohibited imports in admin_web', () {
      final libDir = Directory('lib');
      final prohibitedImports = ['mobile_app/', 'backend/', 'local_server/'];

      final violations = <String>[];
      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          for (final line in content.split('\n')) {
            final trimmed = line.trim();
            if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
              for (final prohibited in prohibitedImports) {
                if (trimmed.contains(prohibited)) {
                  violations.add('${file.path}: $trimmed');
                }
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Prohibited imports found: $violations');
    });

    test('UI/UX Compliance: No emojis used as icons in UI source files', () {
      final emojiRegex = RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);
      final libDir = Directory('lib');
      final violations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');
          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            if (!line.trim().startsWith('//') && !line.trim().startsWith('/*') && !line.trim().startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                violations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Emojis found in source code: $violations');
    });
  });
}
