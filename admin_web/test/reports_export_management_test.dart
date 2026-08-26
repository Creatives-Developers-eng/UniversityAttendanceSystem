import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/reports/models/report_model.dart';
import 'package:admin_web/features/reports/services/reports_service.dart';
import 'package:admin_web/features/reports/report_preview_dialog.dart';
import 'package:admin_web/features/reports/reports_view.dart';

/// Task 23: Reports & Export View Automated Test Suite
void main() {
  group('Task 23: Reports & Export View Tests', () {
    test('ReportRowItem serializes, deserializes, and computes debarment status accurately', () {
      final json = {
        'student_number': '44101001',
        'student_name': 'أحمد محمد العولقي',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_name': 'شعبة 01',
        'total_sessions': 20,
        'present_count': 19,
        'absent_count': 1,
        'excused_count': 0,
        'attendance_rate': 0.95,
        'absence_rate': 0.05,
        'debarment_status': 'SAFE',
      };

      final safeItem = ReportRowItem.fromJson(json);
      expect(safeItem.studentNumber, '44101001');
      expect(safeItem.isSafe, isTrue);
      expect(safeItem.isDebarred, isFalse);
      expect(safeItem.debarmentStatusArabic, 'منتظم (آمن)');

      final warningJson = {
        'student_number': '44101003',
        'student_name': 'عمر ياسين باوزير',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_name': 'شعبة 01',
        'total_sessions': 20,
        'present_count': 16,
        'absent_count': 4,
        'excused_count': 0,
        'attendance_rate': 0.80,
        'absence_rate': 0.20,
      };
      final warningItem = ReportRowItem.fromJson(warningJson);
      expect(warningItem.isWarning, isTrue);
      expect(warningItem.debarmentStatusArabic, 'إنذار حرمان (> 15%)');

      final debarredJson = {
        'student_number': '44101005',
        'student_name': 'محمد طه العديني',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_name': 'شعبة 01',
        'total_sessions': 20,
        'present_count': 14,
        'absent_count': 6,
        'excused_count': 0,
        'attendance_rate': 0.70,
        'absence_rate': 0.30,
      };
      final debarredItem = ReportRowItem.fromJson(debarredJson);
      expect(debarredItem.isDebarred, isTrue);
      expect(debarredItem.debarmentStatusArabic, 'محروم رسمياً (حرمان)');
    });

    test('ReportsService generates report, handles debarment filter, and exports CSV/PDF', () async {
      final service = ReportsService();

      // 1. Generate Course Summary
      const filter = ReportFilterModel(reportType: ReportType.courseSummary);
      final rows = await service.generateReport(filter);
      expect(rows.length, greaterThanOrEqualTo(4));

      // 2. Generate Debarment & Warnings Report
      const debarmentFilter = ReportFilterModel(reportType: ReportType.absenceWarningsDebarment);
      final debarredRows = await service.generateReport(debarmentFilter);
      expect(debarredRows.every((r) => r.isWarning || r.isDebarred), isTrue);

      // 3. Export CSV Report
      final csv = service.generateCsvReport(rows);
      expect(csv.contains('Student Number,Full Name'), isTrue);
      expect(csv.contains('44101001'), isTrue);

      // 4. Download PDF hook
      final pdfName = await service.downloadReportPdf(filter, rows);
      expect(pdfName.endsWith('.pdf'), isTrue);
    });

    testWidgets('ReportPreviewDialog renders summary, table rows, and export actions', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final service = ReportsService();
      const filter = ReportFilterModel(reportType: ReportType.absenceWarningsDebarment);
      const rows = [
        ReportRowItem(
          studentNumber: '44101003',
          studentName: 'عمر ياسين باوزير',
          courseName: 'هندسة البرمجيات المتقدمة',
          sectionName: 'شعبة 01',
          totalSessions: 24,
          presentCount: 19,
          absentCount: 4,
          excusedCount: 1,
          attendanceRate: 0.79,
          absenceRate: 0.17,
          debarmentStatus: 'WARNING',
        ),
        ReportRowItem(
          studentNumber: '44101005',
          studentName: 'محمد طه العديني',
          courseName: 'هندسة البرمجيات المتقدمة',
          sectionName: 'شعبة 01',
          totalSessions: 24,
          presentCount: 17,
          absentCount: 7,
          excusedCount: 0,
          attendanceRate: 0.71,
          absenceRate: 0.29,
          debarmentStatus: 'DEBARRED',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: ReportPreviewDialog(
              filter: filter,
              rows: rows,
              reportsService: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('كشف الحرمان والطلاب المهددين بالحرمان'), findsOneWidget);
      expect(find.text('إجمالي الطلاب المشمولين'), findsOneWidget);
      expect(find.text('عمر ياسين باوزير'), findsOneWidget);
      expect(find.text('محمد طه العديني'), findsOneWidget);
      expect(find.byKey(const Key('download_excel_btn')), findsOneWidget);
      expect(find.byKey(const Key('download_pdf_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('download_excel_btn')));
      await tester.pumpAndSettle();
    });

    testWidgets('ReportsView renders KPI cards, form selectors, and generates report preview', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: ReportsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('استخراج وتصدير التقارير الإحصائية (Reports & Export)'), findsOneWidget);
      expect(find.text('نسبة الحضور الإجمالية'), findsOneWidget);
      expect(find.text('إعدادات وفلاتر التقرير المطلوب (Report Builder)'), findsOneWidget);
      expect(find.byKey(const Key('generate_report_btn')), findsOneWidget);

      // Tap generate report button
      await tester.tap(find.byKey(const Key('generate_report_btn')));
      await tester.pumpAndSettle();

      // Modal preview should open
      expect(find.byType(ReportPreviewDialog), findsOneWidget);
      expect(find.text('إجمالي الطلاب المشمولين'), findsOneWidget);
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
