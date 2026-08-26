import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/academic_years/models/academic_year_model.dart';
import 'package:admin_web/features/academic_years/services/academic_years_service.dart';
import 'package:admin_web/features/academic_years/academic_year_dialog.dart';
import 'package:admin_web/features/academic_years/academic_years_view.dart';

/// Task 07: Academic Years Management Automated Test Suite
void main() {
  group('Task 07: Academic Years Management Tests', () {
    test('AcademicYearModel serializes, deserializes, and copies correctly', () {
      final json = {
        'id': 'year-2025-2026',
        'name': 'العام الجامعي 2025-2026',
        'code': 'AY-25-26',
        'start_date': '2025-09-01',
        'end_date': '2026-06-30',
        'is_current': true,
        'is_active': true,
        'semesters_count': 2,
      };

      final model = AcademicYearModel.fromJson(json);
      expect(model.id, 'year-2025-2026');
      expect(model.name, 'العام الجامعي 2025-2026');
      expect(model.code, 'AY-25-26');
      expect(model.isCurrent, isTrue);
      expect(model.semestersCount, 2);

      final copy = model.copyWith(isCurrent: false);
      expect(copy.isCurrent, isFalse);
    });

    test('AcademicYearsService enforces single isCurrent year across updates', () async {
      final service = AcademicYearsService();

      // 1. Initial list
      final years = await service.getAcademicYears();
      final currentYears = years.where((y) => y.isCurrent).toList();
      expect(currentYears.length, 1);
      expect(currentYears.first.code, 'AY-25-26');

      // 2. Create new year and set as current
      final newYear = await service.createAcademicYear({
        'name': 'العام الجامعي 2027-2028',
        'code': 'AY-27-28',
        'start_date': '2027-09-01',
        'end_date': '2028-06-30',
        'is_current': true,
      });
      expect(newYear.isCurrent, isTrue);

      final updatedList = await service.getAcademicYears();
      final updatedCurrent = updatedList.where((y) => y.isCurrent).toList();
      expect(updatedCurrent.length, 1);
      expect(updatedCurrent.first.code, 'AY-27-28');

      // 3. Switch back current year
      await service.setCurrentAcademicYear('year-2025-2026');
      final switchedList = await service.getAcademicYears();
      expect(switchedList.firstWhere((y) => y.id == 'year-2025-2026').isCurrent, isTrue);
      expect(switchedList.firstWhere((y) => y.id == newYear.id).isCurrent, isFalse);
    });

    testWidgets('AcademicYearDialog validates form inputs and date consistency', (tester) async {
      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: AcademicYearDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة عام جامعي جديد'), findsOneWidget);
      expect(find.byKey(const Key('year_name_input')), findsOneWidget);
      expect(find.byKey(const Key('year_code_input')), findsOneWidget);
      expect(find.byKey(const Key('pick_start_date_btn')), findsOneWidget);
      expect(find.byKey(const Key('pick_end_date_btn')), findsOneWidget);

      // Submit empty
      await tester.tap(find.byKey(const Key('save_year_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsOneWidget);
      expect(saved, isFalse);

      // Fill in valid data
      await tester.enterText(find.byKey(const Key('year_name_input')), 'العام الجامعي 2028-2029');
      await tester.enterText(find.byKey(const Key('year_code_input')), 'AY-28-29');
      await tester.tap(find.byKey(const Key('save_year_btn')));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('AcademicYearsView renders data table and active year badge', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: AcademicYearsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة السنوات الدراسية'), findsOneWidget);
      expect(find.text('إضافة عام دراسي'), findsOneWidget);
      expect(find.text('العام الحالي النشط'), findsOneWidget);
      expect(find.text('AY-25-26'), findsOneWidget);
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
