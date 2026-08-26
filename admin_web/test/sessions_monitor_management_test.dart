import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/sessions_view/models/session_monitor_model.dart';
import 'package:admin_web/features/sessions_view/services/sessions_monitor_service.dart';
import 'package:admin_web/features/sessions_view/session_details_modal.dart';
import 'package:admin_web/features/sessions_view/sessions_monitor_view.dart';

/// Task 20: Sessions Monitor View Automated Test Suite
void main() {
  group('Task 20: Sessions Monitor View Tests', () {
    test('SessionMonitorModel serializes, deserializes, and computes attendance metrics accurately', () {
      final json = {
        'session_id': 'sess-1',
        'session_code': 'SESS-8812',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'host_type': 'DELEGATE',
        'host_name': 'صالح عبد الله العولقي',
        'host_number': '44101000',
        'hall_name': 'مدرج ابن الهيثم (A1)',
        'total_enrolled': 50,
        'present_count': 40,
        'status': 'ACTIVE',
        'is_synced': true,
        'sync_batch_id': 'batch-01',
        'start_time': DateTime.now().toIso8601String(),
        'ble_nonce_rotations_count': 20,
        'security_anomalies_count': 0,
      };

      final model = SessionMonitorModel.fromJson(json);
      expect(model.sessionId, 'sess-1');
      expect(model.sessionCode, 'SESS-8812');
      expect(model.isActive, isTrue);
      expect(model.attendanceRate, 80.0);
      expect(model.absentCount, 10);
      expect(model.statusArabic, 'جارية الآن');
      expect(model.hostTypeArabic, 'مندوب شعبة');

      final closed = model.copyWith(status: 'CLOSED');
      expect(closed.isClosed, isTrue);
      expect(closed.statusArabic, 'منتهية ومكتملة');
    });

    test('SessionsMonitorService handles live queries, force close, sync, and CSV export', () async {
      final service = SessionsMonitorService();

      // 1. Query All
      final all = await service.getLiveSessions();
      expect(all.length, greaterThanOrEqualTo(3));

      // 2. Search
      final searchResult = await service.getLiveSessions(searchQuery: '8812');
      expect(searchResult.any((s) => s.sessionCode.contains('8812')), isTrue);

      // 3. Force Close
      final closed = await service.forceCloseSession('sess-live-01');
      expect(closed, isTrue);

      // 4. Trigger Sync
      final synced = await service.triggerSessionSync('sess-live-02');
      expect(synced, isTrue);

      // 5. Get Attendance Logs
      final logs = await service.getSessionAttendanceLogs('sess-live-01');
      expect(logs.length, greaterThanOrEqualTo(3));

      // 6. Export CSV
      final csv = service.exportSessionCsv(all.first, logs);
      expect(csv.contains('Session Code,Course,Section'), isTrue);
      expect(csv.contains('Student Number,Full Name'), isTrue);
    });

    testWidgets('SessionDetailsModal renders telemetry, security metrics, and logs', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final session = SessionMonitorModel(
        sessionId: 'sess-test',
        sessionCode: 'SESS-TEST-01',
        courseId: 'crs-01',
        courseCode: 'CS401',
        courseName: 'هندسة البرمجيات المتقدمة',
        sectionId: 'sec-01',
        sectionName: 'شعبة 01',
        hostName: 'صالح عبد الله العولقي',
        hostNumber: '44101000',
        totalEnrolled: 40,
        presentCount: 36,
        absentCount: 4,
        startTime: DateTime.now(),
        bleNonceRotationsCount: 12,
        securityAnomaliesCount: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: SessionDetailsModal(session: session),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تفاصيل الجلسة: SESS-TEST-01'), findsOneWidget);
      expect(find.text('إجمالي المسجلين'), findsOneWidget);
      expect(find.text('الحاضرين'), findsOneWidget);
      expect(find.text('دورات تشفير BLE: 12'), findsOneWidget);
      expect(find.text('تصدير كشف الجلسة (CSV)'), findsOneWidget);
      expect(find.byKey(const Key('force_close_session_btn')), findsOneWidget);
    });

    testWidgets('SessionsMonitorView renders live dashboard cards, search, and data table', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: SessionsMonitorView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('مراقبة الجلسات الحية (Sessions Live Monitor)'), findsOneWidget);
      expect(find.text('جلسات جارية الآن'), findsOneWidget);
      expect(find.text('إجمالي الحاضرين'), findsOneWidget);
      expect(find.text('SESS-8812'), findsOneWidget);
      expect(find.text('صالح عبد الله العولقي'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_sessions_input')), '8813');
      await tester.pumpAndSettle();

      expect(find.text('SESS-8813'), findsOneWidget);
      expect(find.text('SESS-8812'), findsNothing);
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
