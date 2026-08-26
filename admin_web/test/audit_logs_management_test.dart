import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/audit_logs/models/audit_log_model.dart';
import 'package:admin_web/features/audit_logs/services/audit_logs_service.dart';
import 'package:admin_web/features/audit_logs/log_details_dialog.dart';
import 'package:admin_web/features/audit_logs/audit_log_view.dart';

/// Task 24: Audit Log View Automated Test Suite
void main() {
  group('Task 24: Audit Log View Tests', () {
    test('AuditLogModel serializes, deserializes, and computes severities accurately', () {
      final json = {
        'id': 'log-1',
        'action': 'SESSION_FORCE_CLOSED',
        'performed_by_user_id': 'usr-admin-1',
        'performed_by_user_name': 'د. مشعل الحاج',
        'performed_by_user_email': 'admin@university.edu',
        'user_role': 'ADMIN',
        'target_entity': 'Session (SESS-8815)',
        'severity': 'CRITICAL',
        'details': 'إنهاء قسري فوري لجلسة التحضير بسبب رصد نشاط غير مصرح به',
        'metadata': {'session_id': 'sess-8815', 'anomalies_count': 3},
        'ip_address': '192.168.1.10',
        'timestamp': DateTime.now().toIso8601String(),
      };

      final model = AuditLogModel.fromJson(json);
      expect(model.id, 'log-1');
      expect(model.isCritical, isTrue);
      expect(model.severityArabic, 'حرج (أمني)');
      expect(model.actionArabic, 'إنهاء قسري لجلسة تحضير');
      expect(model.userRoleArabic, 'مسؤول نظام (عمادة)');
      expect(model.metadata?['anomalies_count'], 3);

      final warning = model.copyWith(severity: 'WARNING');
      expect(warning.isWarning, isTrue);
      expect(warning.severityArabic, 'تحذير');
    });

    test('AuditLogsService performs queries, advanced filtering, and CSV export', () async {
      final service = AuditLogsService();

      // 1. Query All
      final all = await service.getAuditLogs();
      expect(all.length, greaterThanOrEqualTo(5));

      // 2. Search
      final searchResult = await service.getAuditLogs(searchQuery: 'العولقي');
      expect(searchResult.any((l) => l.targetEntity.contains('العولقي') || l.details.contains('العولقي')), isTrue);

      // 3. Filter by Severity
      final criticalList = await service.getAuditLogs(severity: 'CRITICAL');
      expect(criticalList.every((l) => l.isCritical), isTrue);

      // 4. Export CSV
      final csv = service.exportAuditLogsCsv(all);
      expect(csv.contains('ID,Timestamp,Action,Severity'), isTrue);
      expect(csv.contains('log-101'), isTrue);
    });

    testWidgets('LogDetailsDialog renders actor details, IP, metadata payload, and closes', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final log = AuditLogModel(
        id: 'log-test-1',
        action: 'DEVICE_SECURITY_RESET',
        performedByUserId: 'usr-admin-1',
        performedByUserName: 'د. مشعل الحاج',
        performedByUserEmail: 'admin@university.edu',
        userRole: 'ADMIN',
        targetEntity: 'Student (44101001)',
        severity: 'WARNING',
        details: 'فك ارتباط الجهاز السابق وتصفير التوقيع الحيوي',
        metadata: const {'reason': 'فقدان الهاتف', 'reset_by': 'Admin'},
        ipAddress: '192.168.1.10',
        userAgent: 'Chrome 128 / Windows',
        timestamp: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: LogDetailsDialog(log: log),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إعادة ضبط أمان جهاز طالب'), findsOneWidget);
      expect(find.text('د. مشعل الحاج'), findsOneWidget);
      expect(find.text('192.168.1.10'), findsOneWidget);
      expect(find.text('Student (44101001)'), findsOneWidget);
      expect(find.text('reason: فقدان الهاتف'), findsOneWidget);
      expect(find.byKey(const Key('close_log_details_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('close_log_details_btn')));
      await tester.pumpAndSettle();
    });

    testWidgets('AuditLogView renders KPI cards, data table, and triggers details modal', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: AuditLogView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('سجلات التدقيق والعمليات الأمنية (Audit Logs & Security Trail)'), findsOneWidget);
      expect(find.text('تصدير السجلات (CSV)'), findsOneWidget);
      expect(find.text('إجمالي العمليات المدققة'), findsOneWidget);
      expect(find.text('أحداث أمنية حرجة'), findsOneWidget);
      expect(find.text('توليد رموز التفعيل'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_audit_logs_input')), 'SESS-8815');
      await tester.pumpAndSettle();

      expect(find.text('إنهاء قسري لجلسة تحضير'), findsOneWidget);
      expect(find.text('توليد رموز التفعيل'), findsNothing);

      // Open details dialog
      final detailsBtn = find.byKey(const Key('view_log_btn_log-104'));
      await tester.ensureVisible(detailsBtn);
      await tester.pumpAndSettle();
      await tester.tap(detailsBtn);
      await tester.pumpAndSettle();

      expect(find.text('حمولة البيانات الوصفية (Metadata Payload):'), findsOneWidget);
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
