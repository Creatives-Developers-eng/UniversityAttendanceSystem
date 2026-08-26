import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/enrollments/models/enrollment_model.dart';
import 'package:admin_web/features/enrollments/services/enrollments_service.dart';
import 'package:admin_web/features/enrollments/batch_enroll_dialog.dart';
import 'package:admin_web/features/enrollments/enrollments_view.dart';

/// Task 17: Enrollments Management Automated Test Suite
void main() {
  group('Task 17: Enrollments Management Tests', () {
    test('EnrollmentModel serializes, deserializes, and computes status accurately', () {
      final json = {
        'id': 'enr-1',
        'student_id': 'std-1',
        'student_number': '44101001',
        'student_name': 'أحمد محمد العولقي',
        'section_id': 'sec-01',
        'section_name': 'شعبة 01 (نظري)',
        'course_id': 'crs-01',
        'course_code': 'CS401',
        'course_name': 'هندسة البرمجيات المتقدمة',
        'department_name': 'علوم الحاسوب',
        'status': 'ACTIVE',
        'enrolled_at': DateTime.now().toIso8601String(),
      };

      final model = EnrollmentModel.fromJson(json);
      expect(model.id, 'enr-1');
      expect(model.studentNumber, '44101001');
      expect(model.isActive, isTrue);
      expect(model.statusArabic, 'مسجل ونشط');

      final dropped = model.copyWith(status: EnrollmentStatus.dropped);
      expect(dropped.isDropped, isTrue);
      expect(dropped.statusArabic, 'منسحب');
    });

    test('EnrollmentsService performs queries, batch enrollment, transfer, and drop', () async {
      final service = EnrollmentsService();

      // 1. Query All
      final all = await service.getEnrollments();
      expect(all.length, greaterThanOrEqualTo(3));

      // 2. Search
      final searchResult = await service.getEnrollments(searchQuery: 'المنصوري');
      expect(searchResult.any((e) => e.studentName.contains('المنصوري')), isTrue);

      // 3. Single Enroll
      final single = await service.enrollSingleStudent(
        studentId: 'std-10',
        studentNumber: '44101010',
        studentName: 'طالب مستجد',
        sectionId: 'sec-01',
        sectionName: 'شعبة 01',
        courseId: 'crs-01',
        courseCode: 'CS401',
        courseName: 'هندسة البرمجيات المتقدمة',
      );
      expect(single.studentNumber, '44101010');

      // 4. Batch Enroll
      final batch = await service.enrollBatchStudents(
        students: [
          {'id': 'std-11', 'studentNumber': '44101011', 'fullName': 'طالب دفعة 1'},
          {'id': 'std-12', 'studentNumber': '44101012', 'fullName': 'طالب دفعة 2'},
        ],
        sectionId: 'sec-02',
        sectionName: 'شعبة 02',
        courseId: 'crs-01',
        courseCode: 'CS401',
        courseName: 'هندسة البرمجيات المتقدمة',
      );
      expect(batch.length, 2);

      // 5. Transfer
      final transferred = await service.transferStudentSection(
        enrollmentId: single.id,
        targetSectionId: 'sec-02',
        targetSectionName: 'شعبة 02',
      );
      expect(transferred.sectionId, 'sec-02');

      // 6. Drop
      final dropped = await service.dropStudentEnrollment(single.id);
      expect(dropped, isTrue);

      // 7. Export CSV
      final csv = service.exportRosterCsv(all);
      expect(csv.contains('Student Number,Full Name'), isTrue);
    });

    testWidgets('BatchEnrollDialog handles selection and batch submission', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool enrolled = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: BatchEnrollDialog(
              onEnroll: ({
                required String sectionId,
                required String sectionName,
                required String courseId,
                required String courseCode,
                required String courseName,
                required List<Map<String, String>> selectedStudents,
              }) async {
                enrolled = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الطلاب في الشعبة الدراسية (Batch Enroll)'), findsOneWidget);
      expect(find.byKey(const Key('toggle_select_all_btn')), findsOneWidget);

      // Tap select all
      await tester.tap(find.byKey(const Key('toggle_select_all_btn')));
      await tester.pumpAndSettle();

      final confirmBtn = find.byKey(const Key('confirm_enroll_batch_btn'));
      await tester.ensureVisible(confirmBtn);
      await tester.pumpAndSettle();
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(enrolled, isTrue);
    });

    testWidgets('EnrollmentsView renders data table, search, and export roster', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: EnrollmentsView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة تسجيل وتوزيع الطلاب بالشعب'), findsOneWidget);
      expect(find.text('تسجيل دفعة طلاب'), findsOneWidget);
      expect(find.text('تصدير الكشف'), findsOneWidget);
      expect(find.text('44101001'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_enrollments_input')), 'المنصوري');
      await tester.pumpAndSettle();

      expect(find.text('سارة خالد المنصوري'), findsOneWidget);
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
