import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/manual_attendance/models/manual_approval_model.dart';
import 'package:admin_web/features/manual_attendance/services/manual_approvals_service.dart';
import 'package:admin_web/features/manual_attendance/approval_action_dialog.dart';
import 'package:admin_web/features/manual_attendance/manual_approvals_view.dart';

/// Task 22: Manual Attendance Approvals Automated Test Suite
void main() {
  group('Task 22: Manual Attendance Approvals Tests', () {
    test('ManualApprovalModel serializes, deserializes, and computes statuses accurately', () {
      final json = {
        'id': 'appr-1',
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
        'submitted_by_teacher_id': 'tch-1',
        'submitted_by_teacher_name': 'أ.د. عبد الرحمن الحمادي',
        'submitted_by_teacher_title': 'أستاذ دكتور',
        'reason': 'عذر طبي رسمي معتمد',
        'status': 'PENDING',
        'submitted_at': DateTime.now().toIso8601String(),
      };

      final model = ManualApprovalModel.fromJson(json);
      expect(model.id, 'appr-1');
      expect(model.studentNumber, '44101001');
      expect(model.isPending, isTrue);
      expect(model.isApproved, isFalse);
      expect(model.statusArabic, 'قيد المراجعة');

      final approved = model.copyWith(status: 'APPROVED', reviewNotes: 'معتمد');
      expect(approved.isApproved, isTrue);
      expect(approved.statusArabic, 'معتمد ومقبول');

      final rejected = model.copyWith(status: 'REJECTED');
      expect(rejected.isRejected, isTrue);
      expect(rejected.statusArabic, 'مرفوض');
    });

    test('ManualApprovalsService performs queries, approval, rejection, and CSV export', () async {
      final service = ManualApprovalsService();

      // 1. Query All
      final all = await service.getApprovals();
      expect(all.length, greaterThanOrEqualTo(4));

      // 2. Search
      final searchResult = await service.getApprovals(searchQuery: 'باوزير');
      expect(searchResult.any((a) => a.studentName.contains('باوزير')), isTrue);

      // 3. Filter by Status
      final pendingList = await service.getApprovals(status: 'PENDING');
      expect(pendingList.every((a) => a.status == 'PENDING'), isTrue);

      // 4. Approve Request
      final approved = await service.approveRequest('appr-02', notes: 'تم التأكد والاعتماد');
      expect(approved.isApproved, isTrue);
      expect(approved.reviewNotes, 'تم التأكد والاعتماد');

      // 5. Reject Request
      final rejected = await service.rejectRequest('appr-03', reason: 'عدم كفاية المبرر');
      expect(rejected.isRejected, isTrue);
      expect(rejected.reviewNotes, 'عدم كفاية المبرر');

      // 6. Export CSV
      final csv = service.exportApprovalsCsv(all);
      expect(csv.contains('Student Number,Student Name'), isTrue);
      expect(csv.contains('44101001'), isTrue);
    });

    testWidgets('ApprovalActionDialog validates rejection reason and executes action', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final approval = ManualApprovalModel(
        id: 'appr-test',
        studentId: 'std-1',
        studentNumber: '44101001',
        studentName: 'أحمد محمد العولقي',
        sessionId: 'sess-8812',
        sessionCode: 'SESS-8812',
        courseId: 'crs-01',
        courseCode: 'CS401',
        courseName: 'هندسة البرمجيات المتقدمة',
        sectionId: 'sec-01',
        sectionName: 'شعبة 01',
        submittedByTeacherId: 'tch-1',
        submittedByTeacherName: 'أ.د. عبد الرحمن الحمادي',
        reason: 'خلل في البلوتوث',
        submittedAt: DateTime.now(),
      );

      bool confirmed = false;

      // Test Rejection dialog (validation)
      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: ApprovalActionDialog(
              approval: approval,
              isApproving: false,
              onConfirm: (notes) async {
                confirmed = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('رفض طلب التحضير اليدوي'), findsOneWidget);
      expect(find.text('سبب الرفض والمبرر الإداري *:'), findsOneWidget);

      final submitBtn = find.byKey(const Key('confirm_approval_action_btn'));
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      // Reason is empty -> should show validation error
      expect(find.text('يرجى توضيح سبب الرفض وإبلاغ الأستاذ'), findsOneWidget);

      // Enter reason and submit
      await tester.enterText(find.byKey(const Key('approval_notes_input')), 'عذر غير مستوف للشروط');
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
    });

    testWidgets('ManualApprovalsView renders stat cards, data table, and action triggers', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: ManualApprovalsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('اعتماد طلبات التحضير اليدوي (Manual Attendance Approvals)'), findsOneWidget);
      expect(find.text('تصدير الطلبات (CSV)'), findsOneWidget);
      expect(find.text('قيد المراجعة والانتظار'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_approvals_input')), 'باوزير');
      await tester.pumpAndSettle();

      expect(find.text('عمر ياسين باوزير'), findsOneWidget);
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
