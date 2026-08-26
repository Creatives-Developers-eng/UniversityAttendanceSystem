import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/students/models/student_model.dart';
import 'package:admin_web/features/students/services/students_service.dart';
import 'package:admin_web/features/students/student_details_dialog.dart';
import 'package:admin_web/features/students/students_list_view.dart';

/// Task 11: Students Management Automated Test Suite
void main() {
  group('Task 11: Students Management Tests', () {
    test('StudentModel serializes, deserializes, and copies correctly', () {
      final json = {
        'id': 'std-1',
        'student_number': '44101001',
        'full_name': 'أحمد محمد العولقي',
        'email': 'ahmed@univ.edu',
        'phone': '+967771234567',
        'department_id': 'dept-01',
        'department_name': 'علوم الحاسوب',
        'level': 4,
        'has_biometric_template': true,
        'has_bound_device': true,
        'bound_device_id': 'dev-1',
        'bound_device_name': 'Google Pixel 7',
        'is_active': true,
      };

      final model = StudentModel.fromJson(json);
      expect(model.id, 'std-1');
      expect(model.studentNumber, '44101001');
      expect(model.hasBoundDevice, isTrue);
      expect(model.hasBiometricTemplate, isTrue);
      expect(model.levelArabic, 'المستوى 4');

      final copy = model.copyWith(level: 5, hasBoundDevice: false);
      expect(copy.level, 5);
      expect(copy.hasBoundDevice, isFalse);
    });

    test('StudentsService performs CRUD, filtering, and device/biometric security reset', () async {
      final service = StudentsService();

      // 1. Get All
      final list = await service.getStudents();
      expect(list.length, greaterThanOrEqualTo(4));

      // 2. Filter by Level
      final level4 = await service.getStudents(level: 4);
      expect(level4.every((s) => s.level == 4), isTrue);

      // 3. Search
      final searchResult = await service.getStudents(searchQuery: 'الشامي');
      expect(searchResult.any((s) => s.fullName.contains('الشامي')), isTrue);

      // 4. Create new student
      final newStd = await service.createStudent({
        'student_number': '44101099',
        'full_name': 'عمر سالم بن محفوظ',
        'email': 'omar@univ.edu',
        'department_id': 'dept-01',
        'level': 2,
      });
      expect(newStd.studentNumber, '44101099');

      // 5. Update student
      final updated = await service.updateStudent(newStd.id, {
        'full_name': 'عمر سالم محفوظ الأهدل',
      });
      expect(updated.fullName, 'عمر سالم محفوظ الأهدل');

      // 6. Reset Device & Biometrics
      final deviceReset = await service.resetStudentDevice('std-1');
      expect(deviceReset, isTrue);

      final biometricsReset = await service.resetStudentBiometrics('std-1');
      expect(biometricsReset, isTrue);

      // 7. Delete
      final deleted = await service.deleteStudent(newStd.id);
      expect(deleted, isTrue);
    });

    testWidgets('StudentDetailsDialog validates required fields and triggers security reset', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool saved = false;
      const testStudent = StudentModel(
        id: 'std-test',
        studentNumber: '44101050',
        fullName: 'طارق عبد الله سعيد',
        email: 'tariq@univ.edu',
        departmentId: 'dept-01',
        departmentName: 'علوم الحاسوب',
        level: 3,
        hasBoundDevice: true,
        boundDeviceName: 'iPhone 14 Pro',
        hasBiometricTemplate: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: StudentDetailsDialog(
              student: testStudent,
              onSave: (data) async {
                saved = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الملف الأكاديمي للطالب'), findsOneWidget);
      expect(find.byKey(const Key('student_number_input')), findsOneWidget);
      expect(find.byKey(const Key('student_name_input')), findsOneWidget);
      expect(find.byKey(const Key('reset_device_btn')), findsOneWidget);
      expect(find.byKey(const Key('reset_biometrics_btn')), findsOneWidget);

      // Trigger reset device
      final resetBtn = find.byKey(const Key('reset_device_btn'));
      await tester.ensureVisible(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('تم إلغاء ربط الجهاز بنجاح'), findsOneWidget);

      // Save
      final saveBtn = find.byKey(const Key('save_student_btn'));
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(saved, isTrue);
    });

    testWidgets('StudentsListView renders data table, search, and pagination', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: StudentsListView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة حسابات الطلاب'), findsOneWidget);
      expect(find.text('تسجيل طالب جديد'), findsOneWidget);
      expect(find.text('44101001'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);

      // Test Search
      await tester.enterText(find.byKey(const Key('search_student_input')), 'بلال');
      await tester.pumpAndSettle();

      expect(find.text('بلال خالد الشامي'), findsOneWidget);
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
