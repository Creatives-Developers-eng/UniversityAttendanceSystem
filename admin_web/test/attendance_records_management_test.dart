import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/attendance_view/models/attendance_record_model.dart';
import 'package:admin_web/features/attendance_view/services/attendance_records_service.dart';
import 'package:admin_web/features/attendance_view/attendance_filter_bar.dart';
import 'package:admin_web/features/attendance_view/attendance_records_view.dart';

/// Task 21: Attendance Records View Automated Test Suite
void main() {
  group('Task 21: Attendance Records View Tests', () {
    test('AttendanceRecordModel serializes, deserializes, and computes status accurately', () {
      final json = {
        'id': 'att-1',
        'student_id': 'std-1',
        'student_number': '44101001',
        'student_name': 'أحمد محمد العولقي',
        'session_id': 'sess-8812',
        'session_code': 'SESS-8812',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'status': 'PRESENT',
        'verification_method': 'BLE',
        'verification_score': 0.98,
        'check_in_time': DateTime.now().toIso8601String(),
        'date': DateTime.now().toIso8601String(),
        'verified_by': 'نظام BLE الآلي',
        'is_synced': true,
      };

      final model = AttendanceRecordModel.fromJson(json);
      expect(model.id, 'att-1');
      expect(model.studentNumber, '44101001');
      expect(model.isPresent, isTrue);
      expect(model.statusArabic, 'حاضر');
      expect(model.methodArabic, 'بث البلوتوث (BLE)');

      final excused = model.copyWith(
        status: 'EXCUSED',
        excuseReason: 'عذر مرضي معتمد',
      );
      expect(excused.isExcused, isTrue);
      expect(excused.statusArabic, 'معذور');
      expect(excused.excuseReason, 'عذر مرضي معتمد');
    });

    test('AttendanceRecordsService performs queries, advanced filtering, updates, and CSV export', () async {
      final service = AttendanceRecordsService();

      // 1. Query All
      final all = await service.getAttendanceRecords();
      expect(all.length, greaterThanOrEqualTo(5));

      // 2. Search
      final searchResult = await service.getAttendanceRecords(searchQuery: 'المنصوري');
      expect(searchResult.any((r) => r.studentName.contains('المنصوري')), isTrue);

      // 3. Filter by Status
      final excusedList = await service.getAttendanceRecords(status: 'EXCUSED');
      expect(excusedList.every((r) => r.status == 'EXCUSED'), isTrue);

      // 4. Update Status
      final updated = await service.updateRecordStatus(
        'att-04',
        'EXCUSED',
        reason: 'تقرير طبي من المستشفى',
      );
      expect(updated.status, 'EXCUSED');
      expect(updated.excuseReason, 'تقرير طبي من المستشفى');

      // 5. Export CSV
      final csv = service.exportAttendanceCsv(all);
      expect(csv.contains('Student Number,Full Name'), isTrue);
      expect(csv.contains('44101001'), isTrue);
    });

    testWidgets('AttendanceFilterBar handles inputs, dropdowns, and reset trigger', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool resetTriggered = false;
      String currentSearch = '';

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: AttendanceFilterBar(
              searchQuery: currentSearch,
              courses: const [],
              sections: const [],
              onSearchChanged: (val) => currentSearch = val,
              onCourseChanged: (_) {},
              onSectionChanged: (_) {},
              onStatusChanged: (_) {},
              onMethodChanged: (_) {},
              onReset: () => resetTriggered = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_search_input')), findsOneWidget);
      expect(find.byKey(const Key('attendance_status_filter')), findsOneWidget);
      expect(find.byKey(const Key('attendance_method_filter')), findsOneWidget);

      await tester.tap(find.byKey(const Key('attendance_reset_filters_btn')));
      await tester.pumpAndSettle();

      expect(resetTriggered, isTrue);
    });

    testWidgets('AttendanceRecordsView renders metrics, data table, and handles status update', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: AttendanceRecordsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('استعراض وتدقيق سجلات الحضور (Attendance Records)'), findsOneWidget);
      expect(find.text('تصدير السجلات (CSV)'), findsOneWidget);
      expect(find.text('إجمالي السجلات'), findsOneWidget);
      expect(find.text('44101001'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);

      // Open Edit Status Dialog
      final editBtn = find.byKey(const Key('edit_record_btn_att-01'));
      await tester.ensureVisible(editBtn);
      await tester.pumpAndSettle();
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      expect(find.text('تعديل حالة الحضور للطالب'), findsOneWidget);
      expect(find.byKey(const Key('confirm_edit_status_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_edit_status_btn')));
      await tester.pumpAndSettle();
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
