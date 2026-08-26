import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/sections/models/section_model.dart';
import 'package:admin_web/features/sections/services/sections_service.dart';
import 'package:admin_web/features/sections/section_form_dialog.dart';
import 'package:admin_web/features/sections/sections_list_view.dart';

/// Task 10: Sections Management Automated Test Suite
void main() {
  group('Task 10: Sections Management Tests', () {
    test('SectionModel serializes, deserializes, and computes occupancyRate correctly', () {
      final json = {
        'id': 'sec-cs101-01',
        'code': 'SEC-01',
        'name': 'الشعبة الأولى - نظري',
        'course_id': 'course-cs-101',
        'course_name': 'مقدمة في البرمجة المتقدمة',
        'section_type': 'THEORY',
        'capacity': 60,
        'enrolled_count': 30,
        'classroom': 'مدرج A1',
        'is_active': true,
      };

      final model = SectionModel.fromJson(json);
      expect(model.id, 'sec-cs101-01');
      expect(model.code, 'SEC-01');
      expect(model.isTheory, isTrue);
      expect(model.isPractical, isFalse);
      expect(model.occupancyRate, 0.5);

      final copy = model.copyWith(enrolledCount: 60, sectionType: 'PRACTICAL');
      expect(copy.occupancyRate, 1.0);
      expect(copy.isPractical, isTrue);
    });

    test('SectionsService performs full CRUD and filters by course and sectionType', () async {
      final service = SectionsService();

      // 1. Get All
      final all = await service.getSections();
      expect(all.length, greaterThanOrEqualTo(3));

      // 2. Filter by type
      final practicals = await service.getSections(sectionType: 'PRACTICAL');
      expect(practicals.every((s) => s.sectionType == 'PRACTICAL'), isTrue);

      // 3. Create new section
      final newSec = await service.createSection({
        'code': 'LAB-02',
        'name': 'مجموعة العملي (ب)',
        'course_id': 'course-cs-101',
        'course_name': 'مقدمة في البرمجة المتقدمة',
        'section_type': 'PRACTICAL',
        'capacity': 25,
        'classroom': 'معمل 4',
      });
      expect(newSec.code, 'LAB-02');
      expect(newSec.isPractical, isTrue);

      // 4. Update
      final updated = await service.updateSection(newSec.id, {
        'name': 'مجموعة العملي المتقدمة (ب)',
      });
      expect(updated.name, 'مجموعة العملي المتقدمة (ب)');

      // 5. Toggle Status
      final toggled = await service.toggleStatus(newSec.id, false);
      expect(toggled, isTrue);

      // 6. Delete
      final deleted = await service.deleteSection(newSec.id);
      expect(deleted, isTrue);
    });

    testWidgets('SectionFormDialog validates required inputs and capacity', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: SectionFormDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة شعبة دراسية جديدة'), findsOneWidget);
      expect(find.byKey(const Key('section_code_input')), findsOneWidget);
      expect(find.byKey(const Key('section_name_input')), findsOneWidget);
      expect(find.byKey(const Key('section_capacity_input')), findsOneWidget);

      // Trigger empty code validation
      await tester.enterText(find.byKey(const Key('section_code_input')), '');
      await tester.tap(find.byKey(const Key('save_section_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsOneWidget);
      expect(saved, isFalse);

      // Fill in valid data
      await tester.enterText(find.byKey(const Key('section_code_input')), 'SEC-02');
      await tester.enterText(find.byKey(const Key('section_name_input')), 'الشعبة الثانية');
      await tester.enterText(find.byKey(const Key('section_capacity_input')), '40');
      await tester.tap(find.byKey(const Key('save_section_btn')));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('SectionsListView renders table and handles search', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: SectionsListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة الشعب والمجموعات الدراسية'), findsOneWidget);
      expect(find.text('إضافة شعبة جديدة'), findsOneWidget);
      expect(find.text('SEC-01'), findsWidgets);
      expect(find.text('LAB-01'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_section_input')), 'مجموعة العملي');
      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((w) => w is Text && w.data == 'مجموعة العملي (أ)'), findsOneWidget);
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
