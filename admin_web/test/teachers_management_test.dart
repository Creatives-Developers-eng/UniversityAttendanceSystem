import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/teachers/models/teacher_model.dart';
import 'package:admin_web/features/teachers/services/teachers_service.dart';
import 'package:admin_web/features/teachers/teacher_form_dialog.dart';
import 'package:admin_web/features/teachers/teachers_list_view.dart';

/// Task 14: Teachers Management Automated Test Suite
void main() {
  group('Task 14: Teachers Management Tests', () {
    test('TeacherModel serializes, deserializes, and computes classification correctly', () {
      final json = {
        'id': 'tch-1',
        'teacher_number': 'EMP-1001',
        'full_name': 'أ.د. عبد الرحمن الحمادي',
        'email': 'a.alhammadi@university.edu',
        'phone': '+967771122334',
        'department_id': 'dept-01',
        'department_name': 'علوم الحاسوب',
        'academic_title': 'أستاذ دكتور',
        'teacher_type': 'THEORETICAL',
        'assigned_sections_count': 3,
        'is_active': true,
      };

      final model = TeacherModel.fromJson(json);
      expect(model.id, 'tch-1');
      expect(model.teacherNumber, 'EMP-1001');
      expect(model.isTheoretical, isTrue);
      expect(model.isPractical, isFalse);
      expect(model.teacherTypeArabic, 'نظري');

      final practical = model.copyWith(teacherType: 'PRACTICAL');
      expect(practical.isPractical, isTrue);
      expect(practical.isTheoretical, isFalse);
      expect(practical.teacherTypeArabic, 'عملي');

      final both = model.copyWith(teacherType: 'BOTH');
      expect(both.isBoth, isTrue);
      expect(both.isTheoretical, isTrue);
      expect(both.isPractical, isTrue);
      expect(both.teacherTypeArabic, 'نظري وعملي');
    });

    test('TeachersService performs full CRUD and filters by department and type', () async {
      final service = TeachersService();

      // 1. Get All
      final all = await service.getTeachers();
      expect(all.length, greaterThanOrEqualTo(4));

      // 2. Filter by Type
      final practicals = await service.getTeachers(teacherType: 'PRACTICAL');
      expect(practicals.every((t) => t.isPractical), isTrue);

      // 3. Search
      final searchResult = await service.getTeachers(searchQuery: 'اليافعي');
      expect(searchResult.any((t) => t.fullName.contains('اليافعي')), isTrue);

      // 4. Create Teacher
      final newTch = await service.createTeacher({
        'teacher_number': 'EMP-2001',
        'full_name': 'د. وسيم القدسي',
        'email': 'waseem@university.edu',
        'department_id': 'dept-01',
        'academic_title': 'أستاذ مساعد',
        'teacher_type': 'THEORETICAL',
      });
      expect(newTch.teacherNumber, 'EMP-2001');

      // 5. Update Teacher
      final updated = await service.updateTeacher(newTch.id, {
        'academic_title': 'أستاذ مشارك',
      });
      expect(updated.academicTitle, 'أستاذ مشارك');

      // 6. Toggle Status
      final toggled = await service.toggleTeacherStatus(newTch.id, false);
      expect(toggled, isTrue);

      // 7. Delete Teacher
      final deleted = await service.deleteTeacher(newTch.id);
      expect(deleted, isTrue);
    });

    testWidgets('TeacherFormDialog validates required inputs and email format', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: TeacherFormDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة عضو هيئة تدريس جديد'), findsOneWidget);
      expect(find.byKey(const Key('teacher_number_input')), findsOneWidget);
      expect(find.byKey(const Key('teacher_name_input')), findsOneWidget);
      expect(find.byKey(const Key('teacher_email_input')), findsOneWidget);

      // Try empty submission
      await tester.enterText(find.byKey(const Key('teacher_number_input')), '');
      await tester.tap(find.byKey(const Key('save_teacher_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsWidgets);
      expect(saved, isFalse);

      // Fill in valid data
      await tester.enterText(find.byKey(const Key('teacher_number_input')), 'EMP-3001');
      await tester.enterText(find.byKey(const Key('teacher_name_input')), 'د. أمين المخلافي');
      await tester.enterText(find.byKey(const Key('teacher_email_input')), 'ameen@university.edu');

      final saveBtn = find.byKey(const Key('save_teacher_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('TeachersListView renders data table, search, and type badges', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: TeachersListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة الكادر التدريسي والأكاديمي'), findsOneWidget);
      expect(find.text('إضافة عضو هيئة تدريس'), findsOneWidget);
      expect(find.text('EMP-1001'), findsOneWidget);
      expect(find.text('أ.د. عبد الرحمن الحمادي'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_teacher_input')), 'اليافعي');
      await tester.pumpAndSettle();

      expect(find.text('د. هاني اليافعي'), findsOneWidget);
      expect(find.text('أ.د. عبد الرحمن الحمادي'), findsNothing);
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
