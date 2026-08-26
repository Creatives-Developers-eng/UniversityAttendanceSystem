import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/teacher_assignments/models/teacher_assignment_model.dart';
import 'package:admin_web/features/teacher_assignments/services/teacher_assignments_service.dart';
import 'package:admin_web/features/teacher_assignments/assign_teacher_dialog.dart';
import 'package:admin_web/features/teacher_assignments/teacher_assignments_view.dart';

/// Task 18: Teacher Section Assignments Automated Test Suite
void main() {
  group('Task 18: Teacher Section Assignments Tests', () {
    test('TeacherAssignmentModel serializes, deserializes, and computes roles accurately', () {
      final json = {
        'id': 'ta-1',
        'teacher_id': 'tch-1',
        'teacher_number': 'EMP-1001',
        'teacher_name': 'أ.د. عبد الرحمن الحمادي',
        'academic_title': 'أستاذ دكتور',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'department_name': 'علوم الحاسوب',
        'teaching_role': 'PRIMARY',
        'is_coordinator': true,
        'is_active': true,
        'assigned_at': DateTime.now().toIso8601String(),
      };

      final model = TeacherAssignmentModel.fromJson(json);
      expect(model.id, 'ta-1');
      expect(model.teacherNumber, 'EMP-1001');
      expect(model.isPrimary, isTrue);
      expect(model.isAssistant, isFalse);
      expect(model.isCoordinator, isTrue);
      expect(model.teachingRoleArabic, 'أستاذ رئيسي (نظري)');

      final assistant = model.copyWith(teachingRole: 'ASSISTANT', isCoordinator: false);
      expect(assistant.isAssistant, isTrue);
      expect(assistant.isCoordinator, isFalse);
      expect(assistant.teachingRoleArabic, 'معيد / مشرف عملي');
    });

    test('TeacherAssignmentsService performs CRUD, search, and status toggling', () async {
      final service = TeacherAssignmentsService();

      // 1. Query All
      final all = await service.getAssignments();
      expect(all.length, greaterThanOrEqualTo(3));

      // 2. Search
      final searchResult = await service.getAssignments(searchQuery: 'الحمادي');
      expect(searchResult.any((a) => a.teacherName.contains('الحمادي')), isTrue);

      // 3. Assign Teacher
      final newAssign = await service.assignTeacherToSection({
        'teacher_id': 'tch-4',
        'teacher_number': 'EMP-1004',
        'teacher_name': 'د. سارة المنصوري',
        'academic_title': 'أستاذ مساعد',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'teaching_role': 'CO_LECTURER',
      });
      expect(newAssign.teacherNumber, 'EMP-1004');
      expect(newAssign.isCoLecturer, isTrue);

      // 4. Update Assignment
      final updated = await service.updateAssignment(newAssign.id, {
        'teaching_role': 'PRIMARY',
        'is_coordinator': true,
      });
      expect(updated.isPrimary, isTrue);
      expect(updated.isCoordinator, isTrue);

      // 5. Toggle Status
      final toggled = await service.toggleAssignmentStatus(newAssign.id, false);
      expect(toggled, isTrue);

      // 6. Delete
      final deleted = await service.deleteAssignment(newAssign.id);
      expect(deleted, isTrue);
    });

    testWidgets('AssignTeacherDialog validates inputs and submits assignment', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: AssignTeacherDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إسناد وتكليف أستاذ لشعبة'), findsOneWidget);
      expect(find.byKey(const Key('assignment_teacher_select')), findsOneWidget);
      expect(find.byKey(const Key('assignment_role_select')), findsOneWidget);
      expect(find.byKey(const Key('assignment_coordinator_switch')), findsOneWidget);

      final saveBtn = find.byKey(const Key('save_assignment_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('TeacherAssignmentsView renders data table, search, and coordinator badges', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: TeacherAssignmentsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة تكليفات وأنصبة الأساتذة (Teacher Assignments)'), findsOneWidget);
      expect(find.text('إسناد شعبة جديدة'), findsOneWidget);
      expect(find.text('أ.د. عبد الرحمن الحمادي'), findsOneWidget);
      expect(find.text('منسق'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_assignments_input')), 'القدسي');
      await tester.pumpAndSettle();

      expect(find.text('م. مروان القدسي'), findsOneWidget);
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
