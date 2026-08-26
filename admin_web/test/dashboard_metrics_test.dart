import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/dashboard/models/dashboard_metrics_model.dart';
import 'package:admin_web/features/dashboard/metric_card.dart';
import 'package:admin_web/features/dashboard/charts_widget.dart';
import 'package:admin_web/features/dashboard/dashboard_view.dart';

/// Task 05: Admin Dashboard & Overview Metrics Automated Test Suite
void main() {
  group('Task 05: Admin Dashboard & Overview Metrics Tests', () {
    test('DashboardMetricsModel parses JSON and defaults correctly', () {
      final metrics = DashboardMetricsModel.fromJson(const {});
      expect(metrics.totalStudents, 1250);
      expect(metrics.totalTeachers, 48);
      expect(metrics.totalCourses, 36);
      expect(metrics.activeSessionsCount, 14);
      expect(metrics.overallAttendancePercentage, 91.5);
      expect(metrics.pendingManualApprovals, 7);
      expect(metrics.weeklyTrends.length, 6);
      expect(metrics.departmentSummaries.length, 3);
    });

    testWidgets('MetricCard renders title, value, icon, and trend indicators', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MetricCard(
              title: 'إجمالي الطلاب',
              value: '1,250',
              subtitle: 'طالب مسجل',
              icon: Icons.people_alt_rounded,
              trendText: '+5.2%',
              isPositiveTrend: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إجمالي الطلاب'), findsOneWidget);
      expect(find.text('1,250'), findsOneWidget);
      expect(find.text('+5.2%'), findsOneWidget);
      expect(find.byIcon(Icons.people_alt_rounded), findsOneWidget);
      expect(find.byIcon(Icons.trending_up_rounded), findsOneWidget);
    });

    testWidgets('AttendanceTrendChart renders bar chart and labels', (tester) async {
      const sampleTrends = [
        AttendanceTrendPoint(dayNameAr: 'السبت', attendanceRate: 85.0),
        AttendanceTrendPoint(dayNameAr: 'الأحد', attendanceRate: 92.0),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AttendanceTrendChart(trends: sampleTrends),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('مؤشر الحضور الأسبوعي العام'), findsOneWidget);
      expect(find.text('السبت'), findsOneWidget);
      expect(find.text('الأحد'), findsOneWidget);
    });

    testWidgets('DashboardView renders full responsive metrics layout', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: DashboardView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check header and cards
      expect(find.text('لوحة المؤشرات والعمليات المركزية'), findsOneWidget);
      expect(find.text('إجمالي الطلاب المسجلين'), findsOneWidget);
      expect(find.text('نسبة الحضور الإجمالية'), findsOneWidget);
      expect(find.text('الجلسات الأكاديمية النشطة'), findsOneWidget);
      expect(find.text('طلبات الاعتماد اليدوي'), findsOneWidget);
      expect(find.text('حضور الأقسام العلمية'), findsOneWidget);
      expect(find.text('علوم الحاسوب'), findsOneWidget);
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
