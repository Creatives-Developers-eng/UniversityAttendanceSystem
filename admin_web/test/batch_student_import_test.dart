import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/students/import/models/import_row_model.dart';
import 'package:admin_web/features/students/import/services/batch_import_service.dart';
import 'package:admin_web/features/students/import/import_preview_table.dart';
import 'package:admin_web/features/students/import/student_import_view.dart';

/// Task 12: Batch Student CSV/Excel Import Automated Test Suite
void main() {
  group('Task 12: Batch Student Import Tests', () {
    test('BatchImportService parses CSV and flags validation errors and duplicates', () {
      final service = BatchImportService();
      const csv = 'student_number,full_name,email,department_code,level\n'
          '44101001,أحمد محمد العولقي,ahmed@univ.edu,CS,4\n'
          '44101002,بلال خالد الشامي,invalid-email,CS,4\n'
          '44101001,تكرار الرقم الأكاديمي,duplicate@univ.edu,IS,2\n'
          ',اسم بدون رقم,no_num@univ.edu,SE,1\n'
          '44101005,حسين طارق,hussein@univ.edu,UNKNOWN_DEPT,1\n';

      final rows = service.parseCsvContent(csv, validDepartmentCodes: ['CS', 'IS', 'SE']);
      expect(rows.length, 5);

      // Row 1: Valid
      expect(rows[0].isValid, isTrue);
      expect(rows[0].studentNumber, '44101001');

      // Row 2: Invalid Email
      expect(rows[1].isValid, isFalse);
      expect(rows[1].validationErrors.any((e) => e.contains('البريد')), isTrue);

      // Row 3: Duplicate Student Number
      expect(rows[2].isValid, isFalse);
      expect(rows[2].validationErrors.any((e) => e.contains('مكرر')), isTrue);

      // Row 4: Missing Student Number
      expect(rows[3].isValid, isFalse);
      expect(rows[3].validationErrors.any((e) => e.contains('مطلوب')), isTrue);

      // Row 5: Unknown Department
      expect(rows[4].isValid, isFalse);
      expect(rows[4].validationErrors.any((e) => e.contains('غير مسجل')), isTrue);

      final summary = service.generateSummary(rows);
      expect(summary.totalRows, 5);
      expect(summary.validRows, 1);
      expect(summary.invalidRows, 4);
      expect(summary.duplicateCount, 1);
      expect(summary.canProceedToImport, isTrue);
    });

    test('BatchImportService executes batch import and provides sample template', () async {
      final service = BatchImportService();
      final sample = service.getSampleCsvTemplate();
      expect(sample.contains('student_number'), isTrue);
      expect(sample.contains('ahmed.ali@univ.edu'), isTrue);

      final rows = service.parseCsvContent(sample);
      expect(rows.every((r) => r.isValid), isTrue);

      final result = await service.executeBatchImport(rows);
      expect(result['status'], 'success');
      expect(result['imported_count'], rows.length);
    });

    testWidgets('ImportPreviewTable renders metric badges, filter chips and data table', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const rows = [
        ImportStudentRow(
          rowNumber: 1,
          studentNumber: '44101001',
          fullName: 'أحمد محمد العولقي',
          email: 'ahmed@univ.edu',
          departmentCode: 'CS',
          level: 4,
          status: ImportRowStatus.valid,
        ),
        ImportStudentRow(
          rowNumber: 2,
          studentNumber: '44101002',
          fullName: 'طالب بدون بريد',
          email: '',
          departmentCode: 'CS',
          level: 1,
          validationErrors: ['البريد الإلكتروني مطلوب'],
          status: ImportRowStatus.invalid,
        ),
      ];

      const summary = ImportValidationSummary(
        totalRows: 2,
        validRows: 1,
        invalidRows: 1,
        duplicateCount: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: ImportPreviewTable(
              rows: rows,
              summary: summary,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إجمالي السجلات'), findsOneWidget);
      expect(find.text('سجلات صالحة ومطابقة'), findsOneWidget);
      expect(find.text('سجلات غير صالحة'), findsOneWidget);
      expect(find.text('44101001'), findsOneWidget);
      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);

      // Filter to Valid Only
      await tester.tap(find.text('صالحة فقط (1)'));
      await tester.pumpAndSettle();
      expect(find.text('44101001'), findsOneWidget);
      expect(find.text('طالب بدون بريد'), findsNothing);
    });

    testWidgets('StudentImportView handles full 3-step import flow', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool completed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: StudentImportView(
              onImportCompleted: () => completed = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Upload Step
      expect(find.text('اختيار ورفع الملف'), findsOneWidget);
      expect(find.byKey(const Key('load_sample_csv_btn')), findsOneWidget);

      // Click Load Sample Data
      await tester.tap(find.byKey(const Key('load_sample_csv_btn')));
      await tester.pumpAndSettle();

      // Step 2: Preview Step
      expect(find.text('المعاينة والتحقق من الأخطاء'), findsOneWidget);
      expect(find.byKey(const Key('confirm_import_btn')), findsOneWidget);

      // Confirm Import
      await tester.tap(find.byKey(const Key('confirm_import_btn')));
      await tester.pumpAndSettle();

      // Step 3: Success Step
      expect(find.text('تم استيراد كشف الطلاب بنجاح!'), findsOneWidget);
      expect(find.byKey(const Key('import_another_file_btn')), findsOneWidget);
      expect(completed, isTrue);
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
