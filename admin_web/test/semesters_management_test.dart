import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/semesters/models/semester_model.dart';
import 'package:admin_web/features/semesters/services/semesters_service.dart';
import 'package:admin_web/features/semesters/semester_dialog.dart';
import 'package:admin_web/features/semesters/semesters_view.dart';

/// Task 08: Semesters Management Automated Test Suite
void main() {
  group('Task 08: Semesters Management Tests', () {
    test('SemesterModel serializes, deserializes, and copies correctly', () {
      final json = {
        'id': 'sem-2025-1',
        'academic_year_id': 'year-2025-2026',
        'academic_year_name': 'العام الجامعي 2025-2026',
        'code': 'SEM-25-1',
        'name': 'الفصل الدراسي الأول',
        'term_number': 1,
        'start_date': '2025-09-01',
        'end_date': '2026-01-20',
        'is_current': true,
        'is_active': true,
        'total_courses': 36,
      };

      final model = SemesterModel.fromJson(json);
      expect(model.id, 'sem-2025-1');
      expect(model.name, 'الفصل الدراسي الأول');
      expect(model.code, 'SEM-25-1');
      expect(model.isCurrent, isTrue);
      expect(model.totalCourses, 36);

      final copy = model.copyWith(isCurrent: false, name: 'الفصل الأول المعدل');
      expect(copy.isCurrent, isFalse);
      expect(copy.name, 'الفصل الأول المعدل');
    });

    test('SemestersService enforces single isCurrent semester across updates', () async {
      final service = SemestersService();

      // 1. Initial list
      final semesters = await service.getSemesters();
      final currentSemesters = semesters.where((s) => s.isCurrent).toList();
      expect(currentSemesters.length, 1);
      expect(currentSemesters.first.code, 'SEM-25-1');

      // 2. Create new semester and set as current
      final newSem = await service.createSemester({
        'academic_year_id': 'year-2025-2026',
        'academic_year_name': 'العام الجامعي 2025-2026',
        'code': 'SEM-25-EXTRA',
        'name': 'فصل تدريبي مكثف',
        'term_number': 3,
        'start_date': '2026-08-01',
        'end_date': '2026-08-30',
        'is_current': true,
      });
      expect(newSem.isCurrent, isTrue);

      final updatedList = await service.getSemesters();
      final updatedCurrent = updatedList.where((s) => s.isCurrent).toList();
      expect(updatedCurrent.length, 1);
      expect(updatedCurrent.first.code, 'SEM-25-EXTRA');

      // 3. Switch back current semester
      await service.setCurrentSemester('sem-2025-1');
      final switchedList = await service.getSemesters();
      expect(switchedList.firstWhere((s) => s.id == 'sem-2025-1').isCurrent, isTrue);
      expect(switchedList.firstWhere((s) => s.id == newSem.id).isCurrent, isFalse);
    });

    testWidgets('SemesterDialog validates required fields and date consistency', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: SemesterDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة فصل دراسي جديد'), findsOneWidget);
      expect(find.byKey(const Key('semester_name_input')), findsOneWidget);
      expect(find.byKey(const Key('semester_code_input')), findsOneWidget);

      // Trigger empty code validation
      await tester.enterText(find.byKey(const Key('semester_code_input')), '');
      await tester.tap(find.byKey(const Key('save_semester_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsOneWidget);
      expect(saved, isFalse);

      // Fill in valid code and save
      await tester.enterText(find.byKey(const Key('semester_code_input')), 'SEM-25-FALL');
      await tester.tap(find.byKey(const Key('save_semester_btn')));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('SemestersView renders table and active semester badge', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: SemestersView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة الفصول الدراسية'), findsOneWidget);
      expect(find.text('إضافة فصل دراسي'), findsOneWidget);
      expect(find.text('الفصل الحالي النشط'), findsOneWidget);
      expect(find.text('SEM-25-1'), findsOneWidget);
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
