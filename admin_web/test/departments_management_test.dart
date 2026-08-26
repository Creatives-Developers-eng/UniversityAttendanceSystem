import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/departments/models/department_model.dart';
import 'package:admin_web/features/departments/services/departments_service.dart';
import 'package:admin_web/features/departments/department_form_dialog.dart';
import 'package:admin_web/features/departments/departments_list_view.dart';

/// Task 06: Departments Management CRUD Automated Test Suite
void main() {
  group('Task 06: Departments Management CRUD Tests', () {
    test('DepartmentModel serializes, deserializes, and clones correctly', () {
      final json = {
        'id': 'dept-test-1',
        'code': 'AI',
        'name': 'الذكاء الاصطناعي',
        'name_en': 'Artificial Intelligence',
        'head_of_department': 'د. سامر',
        'student_count': 120,
        'teacher_count': 6,
        'is_active': true,
      };

      final model = DepartmentModel.fromJson(json);
      expect(model.id, 'dept-test-1');
      expect(model.code, 'AI');
      expect(model.name, 'الذكاء الاصطناعي');
      expect(model.studentCount, 120);
      expect(model.isActive, isTrue);

      final updated = model.copyWith(isActive: false, studentCount: 150);
      expect(updated.isActive, isFalse);
      expect(updated.studentCount, 150);
      expect(updated.name, 'الذكاء الاصطناعي');
    });

    test('DepartmentsService performs full CRUD lifecycle', () async {
      final service = DepartmentsService();

      // 1. Read
      final list = await service.getDepartments();
      expect(list.length, greaterThanOrEqualTo(3));

      // 2. Create
      final newDept = await service.createDepartment({
        'code': 'CYBER',
        'name': 'الأمن السيبراني',
        'name_en': 'Cybersecurity',
        'head_of_department': 'د. طارق',
        'is_active': true,
      });
      expect(newDept.code, 'CYBER');
      expect(newDept.name, 'الأمن السيبراني');

      // 3. Update
      final updated = await service.updateDepartment(newDept.id, {
        'name': 'الأمن السيبراني والتحري الرقمي',
      });
      expect(updated.name, 'الأمن السيبراني والتحري الرقمي');

      // 4. Toggle Status
      final toggled = await service.toggleStatus(newDept.id, false);
      expect(toggled, isTrue);

      // 5. Delete
      final deleted = await service.deleteDepartment(newDept.id);
      expect(deleted, isTrue);
    });

    testWidgets('DepartmentFormDialog validates required inputs', (tester) async {
      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: DepartmentFormDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check fields exist
      expect(find.text('إضافة قسم أكاديمي جديد'), findsOneWidget);
      expect(find.byKey(const Key('dept_code_input')), findsOneWidget);
      expect(find.byKey(const Key('dept_name_input')), findsOneWidget);

      // Submit empty form -> should trigger validation
      await tester.tap(find.byKey(const Key('save_dept_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsOneWidget);
      expect(saved, isFalse);

      // Fill in valid data
      await tester.enterText(find.byKey(const Key('dept_code_input')), 'DATA');
      await tester.enterText(find.byKey(const Key('dept_name_input')), 'علوم البيانات');
      await tester.tap(find.byKey(const Key('save_dept_btn')));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('DepartmentsListView renders table and handles search', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: DepartmentsListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check title and table headers
      expect(find.text('إدارة الأقسام الأكاديمية'), findsOneWidget);
      expect(find.text('إضافة قسم جديد'), findsOneWidget);
      expect(find.text('علوم الحاسوب'), findsOneWidget);
      expect(find.text('نظم المعلومات'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_dept_input')), 'علوم الحاسوب');
      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((w) => w is Text && w.data == 'علوم الحاسوب'), findsOneWidget);
      expect(find.text('نظم المعلومات'), findsNothing);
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
