import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/courses/models/course_model.dart';
import 'package:admin_web/features/courses/services/courses_service.dart';
import 'package:admin_web/features/courses/course_form_dialog.dart';
import 'package:admin_web/features/courses/courses_list_view.dart';

/// Task 09: Courses Management Automated Test Suite
void main() {
  group('Task 09: Courses Management Tests', () {
    test('CourseModel serializes, deserializes, and copies correctly', () {
      final json = {
        'id': 'course-cs-101',
        'code': 'CS101',
        'name': 'مقدمة في البرمجة المتقدمة',
        'name_en': 'Introduction to Advanced Programming',
        'department_id': 'dept-01',
        'department_name': 'علوم الحاسوب',
        'credit_hours': 3,
        'lecture_hours': 2,
        'lab_hours': 2,
        'level': 1,
        'is_active': true,
      };

      final model = CourseModel.fromJson(json);
      expect(model.id, 'course-cs-101');
      expect(model.code, 'CS101');
      expect(model.name, 'مقدمة في البرمجة المتقدمة');
      expect(model.creditHours, 3);
      expect(model.level, 1);
      expect(model.isActive, isTrue);

      final copy = model.copyWith(creditHours: 4, name: 'البرمجة المتقدمة (معدل)');
      expect(copy.creditHours, 4);
      expect(copy.name, 'البرمجة المتقدمة (معدل)');
    });

    test('CoursesService performs full CRUD and filters by department and level', () async {
      final service = CoursesService();

      // 1. Get All
      final all = await service.getCourses();
      expect(all.length, greaterThanOrEqualTo(4));

      // 2. Filter by department
      final csCourses = await service.getCourses(departmentId: 'dept-01');
      expect(csCourses.every((c) => c.departmentId == 'dept-01'), isTrue);

      // 3. Create new course
      final newCourse = await service.createCourse({
        'code': 'CS305',
        'name': 'الذكاء الاصطناعي وتعلم الآلة',
        'name_en': 'Artificial Intelligence & Machine Learning',
        'department_id': 'dept-01',
        'department_name': 'علوم الحاسوب',
        'credit_hours': 3,
        'level': 3,
      });
      expect(newCourse.code, 'CS305');
      expect(newCourse.name, 'الذكاء الاصطناعي وتعلم الآلة');

      // 4. Update
      final updated = await service.updateCourse(newCourse.id, {
        'name': 'الذكاء الاصطناعي المتقدم',
      });
      expect(updated.name, 'الذكاء الاصطناعي المتقدم');

      // 5. Toggle Status
      final toggled = await service.toggleStatus(newCourse.id, false);
      expect(toggled, isTrue);

      // 6. Delete
      final deleted = await service.deleteCourse(newCourse.id);
      expect(deleted, isTrue);
    });

    testWidgets('CourseFormDialog validates required inputs', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: CourseFormDialog(
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إضافة مقرر دراسي جديد'), findsOneWidget);
      expect(find.byKey(const Key('course_code_input')), findsOneWidget);
      expect(find.byKey(const Key('course_name_input')), findsOneWidget);

      // Trigger empty validation
      await tester.tap(find.byKey(const Key('save_course_btn')));
      await tester.pumpAndSettle();

      expect(find.text('مطلوب'), findsOneWidget);
      expect(saved, isFalse);

      // Fill in valid data
      await tester.enterText(find.byKey(const Key('course_code_input')), 'CS202');
      await tester.enterText(find.byKey(const Key('course_name_input')), 'البرمجة كائنية التوجه');
      await tester.tap(find.byKey(const Key('save_course_btn')));
      await tester.pumpAndSettle();

      expect(saved, isTrue);
    });

    testWidgets('CoursesListView renders table and handles search', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: CoursesListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة المقررات الدراسية'), findsOneWidget);
      expect(find.text('إضافة مقرر دراسي'), findsOneWidget);
      expect(find.text('CS101'), findsOneWidget);
      expect(find.text('CS201'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_course_input')), 'هياكل البيانات');
      await tester.pumpAndSettle();

      expect(find.byWidgetPredicate((w) => w is Text && w.data == 'هياكل البيانات والخوارزميات'), findsOneWidget);
      expect(find.text('CS101'), findsNothing);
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
