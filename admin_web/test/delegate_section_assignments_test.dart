import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/delegate_assignments/models/delegate_assignment_model.dart';
import 'package:admin_web/features/delegate_assignments/services/delegate_assignments_service.dart';
import 'package:admin_web/features/delegate_assignments/assign_delegate_dialog.dart';
import 'package:admin_web/features/delegate_assignments/delegate_assignments_view.dart';

/// Task 19: Delegate Section Assignments Automated Test Suite
void main() {
  group('Task 19: Delegate Section Assignments Tests', () {
    test('DelegateAssignmentModel serializes, deserializes, and computes roles accurately', () {
      final json = {
        'id': 'da-1',
        'delegate_id': 'del-1',
        'student_number': '44101000',
        'student_name': 'صالح عبد الله العولقي',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'department_name': 'علوم الحاسوب',
        'is_primary_delegate': true,
        'can_host_offline_session': true,
        'hardware_bound': true,
        'bound_device_id': 'dev-001',
        'bound_device_name': 'Galaxy S22',
        'is_active': true,
        'assigned_at': DateTime.now().toIso8601String(),
      };

      final model = DelegateAssignmentModel.fromJson(json);
      expect(model.id, 'da-1');
      expect(model.studentNumber, '44101000');
      expect(model.isPrimaryDelegate, isTrue);
      expect(model.canHostOfflineSession, isTrue);
      expect(model.roleArabic, 'مندوب رئيسي');

      final assistant = model.copyWith(isPrimaryDelegate: false);
      expect(assistant.isPrimaryDelegate, isFalse);
      expect(assistant.roleArabic, 'مندوب مساعد');
    });

    test('DelegateAssignmentsService handles queries, uniqueness validation, and permission toggling', () async {
      final service = DelegateAssignmentsService();

      // 1. Query All
      final all = await service.getAssignments();
      expect(all.length, greaterThanOrEqualTo(2));

      // 2. Search
      final searchResult = await service.getAssignments(searchQuery: 'العولقي');
      expect(searchResult.any((a) => a.studentName.contains('العولقي')), isTrue);

      // 3. Check existing primary delegate for section
      final existingPrimary = await service.getPrimaryDelegateForSection('sec-01');
      expect(existingPrimary, isNotNull);
      expect(existingPrimary!.sectionId, 'sec-01');

      // 4. Assign new delegate
      final newAssign = await service.assignDelegateToSection({
        'delegate_id': 'del-3',
        'student_number': '44101008',
        'student_name': 'عمر سالم بن محفوظ',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'is_primary_delegate': true,
        'can_host_offline_session': true,
      });
      expect(newAssign.studentNumber, '44101008');

      // 5. Update Assignment
      final updated = await service.updateAssignment(newAssign.id, {
        'is_primary_delegate': false,
        'can_host_offline_session': false,
      });
      expect(updated.isPrimaryDelegate, isFalse);
      expect(updated.canHostOfflineSession, isFalse);

      // 6. Toggle Hosting
      final toggledHosting = await service.toggleHostingPermission(newAssign.id, true);
      expect(toggledHosting, isTrue);

      // 7. Toggle Active Status
      final toggledActive = await service.toggleActiveStatus(newAssign.id, false);
      expect(toggledActive, isTrue);

      // 8. Delete
      final deleted = await service.deleteAssignment(newAssign.id);
      expect(deleted, isTrue);
    });

    testWidgets('AssignDelegateDialog displays form and handles submission', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: AssignDelegateDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تعيين مندوب معتمد للشعبة الدراسية'), findsOneWidget);
      expect(find.byKey(const Key('assignment_delegate_select')), findsOneWidget);
      expect(find.byKey(const Key('assignment_primary_delegate_switch')), findsOneWidget);
      expect(find.byKey(const Key('assignment_offline_hosting_switch')), findsOneWidget);

      final saveBtn = find.byKey(const Key('save_delegate_assignment_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('DelegateAssignmentsView renders stat cards, data table, and search', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: DelegateAssignmentsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة تعيين المناديب للشعب (Delegate Assignments)'), findsOneWidget);
      expect(find.text('تعيين مندوب لشعبة'), findsOneWidget);
      expect(find.text('إجمالي الشعب المسندة'), findsOneWidget);
      expect(find.text('صالح عبد الله العولقي'), findsOneWidget);
      expect(find.text('مخول بالبث'), findsWidgets);

      // Search
      await tester.enterText(find.byKey(const Key('search_delegate_assignments_input')), 'العديني');
      await tester.pumpAndSettle();

      expect(find.text('محمد طه العديني'), findsOneWidget);
      expect(find.text('صالح عبد الله العولقي'), findsNothing);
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
