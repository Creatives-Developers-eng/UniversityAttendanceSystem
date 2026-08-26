import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/permissions/models/role_permission_model.dart';
import 'package:admin_web/features/permissions/services/roles_permissions_service.dart';
import 'package:admin_web/features/permissions/roles_permissions_view.dart';

/// Task 25: Roles & Permissions Matrix View Automated Test Suite
void main() {
  group('Task 25: Roles & Permissions Matrix Tests', () {
    test('RolePermissionEntry serializes, deserializes, and checks role permissions accurately', () {
      final json = {
        'id': 'perm-1',
        'category': 'academicStructure',
        'name': 'إدارة الهيكل الأكاديمي',
        'description': 'إنشاء وتعديل الأقسام والسنوات والمقررات',
        'endpoint_scope': '/api/v1/departments',
        'admin_allowed': true,
        'teacher_allowed': false,
        'delegate_allowed': false,
        'student_allowed': false,
      };

      final entry = RolePermissionEntry.fromJson(json);
      expect(entry.id, 'perm-1');
      expect(entry.category, PermissionCategory.academicStructure);
      expect(entry.category.titleArabic, 'الهياكل والجداول الأكاديمية');
      expect(entry.isAllowedForRole('ADMIN'), isTrue);
      expect(entry.isAllowedForRole('TEACHER'), isFalse);
      expect(entry.isAllowedForRole('STUDENT'), isFalse);

      const mobileOp = RolePermissionEntry(
        id: 'perm-2',
        category: PermissionCategory.mobileOperations,
        name: 'تسجيل الحضور الذاتي',
        description: 'تأكيد الحضور عبر البصمة الحيوية',
        endpointScope: '/api/v1/attendance/verify',
        adminAllowed: false,
        teacherAllowed: false,
        delegateAllowed: true,
        studentAllowed: true,
      );
      expect(mobileOp.isAllowedForRole('STUDENT'), isTrue);
      expect(mobileOp.isAllowedForRole('DELEGATE'), isTrue);
      expect(mobileOp.isAllowedForRole('ADMIN'), isFalse);
    });

    test('RolesPermissionsService queries matrix, filters by category/role, and exports CSV', () async {
      final service = RolesPermissionsService();

      // 1. Query All
      final all = await service.getPermissionsMatrix();
      expect(all.length, greaterThanOrEqualTo(10));

      // 2. Search
      final searchResult = await service.getPermissionsMatrix(searchQuery: 'توليد');
      expect(searchResult.any((p) => p.name.contains('توليد')), isTrue);

      // 3. Filter by Category
      final mobileList = await service.getPermissionsMatrix(category: PermissionCategory.mobileOperations);
      expect(mobileList.every((p) => p.category == PermissionCategory.mobileOperations), isTrue);

      // 4. Filter by Role
      final teacherList = await service.getPermissionsMatrix(roleFilter: 'TEACHER');
      expect(teacherList.every((p) => p.teacherAllowed), isTrue);

      // 5. Export CSV
      final csv = service.exportMatrixCsv(all);
      expect(csv.contains('Category,Capability / Operation,Description'), isTrue);
      expect(csv.contains('ADMIN,TEACHER,DELEGATE,STUDENT'), isTrue);
    });

    testWidgets('RolesPermissionsView renders role overview cards, filter toolbar, and matrix table', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: RolesPermissionsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة الصلاحيات ومصفوفة الأدوار (RBAC & Permissions Matrix)'), findsOneWidget);
      expect(find.text('تصدير المصفوفة (CSV)'), findsOneWidget);
      expect(find.text('مسؤول النظام (ADMIN)'), findsOneWidget);
      expect(find.text('عضو هيئة التدريس (TEACHER)'), findsOneWidget);
      expect(find.text('المندوب المعتمد (DELEGATE)'), findsOneWidget);
      expect(find.text('الطالب الجامعي (STUDENT)'), findsOneWidget);
      expect(find.text('إدارة الهيكل الأكاديمي للكلية'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_matrix_input')), 'البطاقة الجامعية');
      await tester.pumpAndSettle();

      expect(find.text('البطاقة الجامعية الرقمية وسجل الحضور الشخصي'), findsOneWidget);
      expect(find.text('إدارة الهيكل الأكاديمي للكلية'), findsNothing);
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
