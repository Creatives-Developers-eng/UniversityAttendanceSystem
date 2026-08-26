import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/delegates/models/delegate_model.dart';
import 'package:admin_web/features/delegates/services/delegates_service.dart';
import 'package:admin_web/features/delegates/delegate_assign_dialog.dart';
import 'package:admin_web/features/delegates/delegates_view.dart';

/// Task 15: Delegates Management Automated Test Suite
void main() {
  group('Task 15: Delegates Management Tests', () {
    test('DelegateModel serializes and deserializes accurately', () {
      final json = {
        'id': 'del-1',
        'student_id': 'std-1',
        'student_number': '44101001',
        'full_name': 'أحمد محمد العولقي',
        'section_id': 'sec-01',
        'section_name': 'قاعه الرازي (نظري)',
        'course_id': 'crs-01',
        'course_name': 'هندسة برمجيات ',
        'department_name': 'علوم الحاسوب',
        'bound_device_model': 'Samsung Galaxy A54',
        'can_host_sessions': true,
        'is_active': true,
      };

      final model = DelegateModel.fromJson(json);
      expect(model.id, 'del-1');
      expect(model.studentNumber, '44101001');
      expect(model.canHostSessions, isTrue);
      expect(model.boundDeviceModel, 'Samsung Galaxy A54');

      final serialized = model.toJson();
      expect(serialized['can_host_sessions'], isTrue);
      expect(serialized['bound_device_model'], 'Samsung Galaxy A54');

      final updated = model.copyWith(canHostSessions: false, isActive: false);
      expect(updated.canHostSessions, isFalse);
      expect(updated.isActive, isFalse);
    });

    test(
        'DelegatesService performs assignment, queries, toggling, and revoking',
        () async {
      final service = DelegatesService();

      // 1. Get all delegates
      final all = await service.getDelegates();
      expect(all.length, greaterThanOrEqualTo(2));

      // 2. Search
      final searchResult = await service.getDelegates(searchQuery: 'المنصوري');
      expect(searchResult.any((d) => d.fullName.contains('المنصوري')), isTrue);

      // 3. Assign Delegate
      final newDel = await service.assignDelegate({
        'student_id': 'std-5',
        'student_number': '44101005',
        'full_name': 'محمد طه العديني',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01',
        'course_id': 'crs-01',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'can_host_sessions': true,
        'is_active': true,
      });
      expect(newDel.studentNumber, '44101005');

      // 4. Toggle Hosting
      final hostToggled =
          await service.toggleHostingPermission(newDel.id, false);
      expect(hostToggled, isTrue);

      // 5. Toggle Status
      final statusToggled =
          await service.toggleDelegateStatus(newDel.id, false);
      expect(statusToggled, isTrue);

      // 6. Revoke
      final revoked = await service.revokeDelegate(newDel.id);
      expect(revoked, isTrue);
    });

    testWidgets('DelegateAssignDialog handles form selection and submission',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: DelegateAssignDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تعيين مندوب جديد للشعبة'), findsOneWidget);
      expect(find.byKey(const Key('delegate_student_select')), findsOneWidget);
      expect(find.byKey(const Key('delegate_course_select')), findsOneWidget);
      expect(find.byKey(const Key('delegate_hosting_switch')), findsOneWidget);

      final saveBtn = find.byKey(const Key('save_delegate_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets(
        'DelegatesView renders data table, search, and hosting indicators',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: DelegatesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة مناديب الدفعات والشعب'), findsOneWidget);
      expect(find.text('تعيين مندوب لشعبة'), findsOneWidget);
      expect(find.textContaining('44101001'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);
      expect(find.text('مفعل (Server)'), findsWidgets);

      // Search
      await tester.enterText(
          find.byKey(const Key('search_delegate_input')), 'المنصوري');
      await tester.pumpAndSettle();

      expect(find.text('سارة خالد المنصوري'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsNothing);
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
            if (trimmed.startsWith('import ') ||
                trimmed.startsWith('export ')) {
              for (final prohibited in prohibitedImports) {
                if (trimmed.contains(prohibited)) {
                  violations.add('${file.path}: $trimmed');
                }
              }
            }
          }
        }
      }

      expect(violations, isEmpty,
          reason: 'Prohibited imports found: $violations');
    });

    test('UI/UX Compliance: No emojis used as icons in UI source files', () {
      final emojiRegex =
          RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);
      final libDir = Directory('lib');
      final violations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');
          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            if (!line.trim().startsWith('//') &&
                !line.trim().startsWith('/*') &&
                !line.trim().startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                violations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      expect(violations, isEmpty,
          reason: 'Emojis found in source code: $violations');
    });
  });
}
