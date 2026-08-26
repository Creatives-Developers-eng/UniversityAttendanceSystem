import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/students/images/models/student_image_model.dart';
import 'package:admin_web/features/students/images/services/student_images_service.dart';
import 'package:admin_web/features/students/images/widgets/image_quality_badge.dart';
import 'package:admin_web/features/students/images/image_cropper_dialog.dart';
import 'package:admin_web/features/students/images/student_images_view.dart';

/// Task 13: Student Reference Images & Biometric Compliance Automated Test Suite
void main() {
  group('Task 13: Student Reference Images Tests', () {
    test('StudentImageModel validates quality compliance and serializes accurately', () {
      final json = {
        'student_id': 'std-1',
        'student_number': '44101001',
        'full_name': 'أحمد محمد العولقي',
        'department_name': 'علوم الحاسوب',
        'image_url': 'https://example.com/face.jpg',
        'quality_score': 0.92,
        'has_face_detected': true,
        'has_multiple_faces': false,
        'is_lighting_adequate': true,
        'is_centered': true,
        'status': 'enrolled',
      };

      final model = StudentImageModel.fromJson(json);
      expect(model.studentId, 'std-1');
      expect(model.qualityPercentage, 92);
      expect(model.isCompliant, isTrue);
      expect(model.statusArabic, 'معتمدة');

      final nonCompliant = model.copyWith(hasMultipleFaces: true, qualityScore: 0.5);
      expect(nonCompliant.isCompliant, isFalse);
    });

    test('StudentImagesService performs gallery queries, upload, and deletion', () async {
      final service = StudentImagesService();

      // 1. Get All
      final all = await service.getStudentImages();
      expect(all.length, greaterThanOrEqualTo(4));

      // 2. Filter by status
      final enrolled = await service.getStudentImages(statusFilter: ImageStatus.enrolled);
      expect(enrolled.every((i) => i.status == ImageStatus.enrolled), isTrue);

      // 3. Search
      final searchResult = await service.getStudentImages(searchQuery: 'الشامي');
      expect(searchResult.any((i) => i.fullName.contains('الشامي')), isTrue);

      // 4. Upload Reference Image
      final uploaded = await service.uploadReferenceImage(
        studentId: 'std-3',
        imageBase64OrUrl: 'https://example.com/new_face.jpg',
        qualityScore: 0.95,
      );
      expect(uploaded.hasImage, isTrue);
      expect(uploaded.status, ImageStatus.enrolled);

      // 5. Delete Reference Image
      final deleted = await service.deleteReferenceImage('std-3');
      expect(deleted, isTrue);
    });

    testWidgets('ImageQualityBadge renders compliance scores and status correctly', (tester) async {
      const enrolledImage = StudentImageModel(
        studentId: 'std-1',
        studentNumber: '44101001',
        fullName: 'أحمد',
        departmentName: 'CS',
        imageUrl: 'https://example.com/a.jpg',
        qualityScore: 0.94,
        status: ImageStatus.enrolled,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ImageQualityBadge(image: enrolledImage),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('جودة عالية (94%)'), findsOneWidget);
    });

    testWidgets('ImageCropperDialog evaluates quality checklist and allows enrollment', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool enrolled = false;
      const testImage = StudentImageModel(
        studentId: 'std-1',
        studentNumber: '44101001',
        fullName: 'أحمد محمد العولقي',
        departmentName: 'علوم الحاسوب',
        imageUrl: 'https://example.com/img.jpg',
        qualityScore: 0.92,
        status: ImageStatus.enrolled,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: ImageCropperDialog(
              studentImage: testImage,
              onSave: (url, score) async {
                enrolled = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تحديث الصورة المرجعية وفحص الجودة الحيوية'), findsOneWidget);
      expect(find.text('اكتشاف ملامح الوجه بوضوح'), findsOneWidget);
      final enrollBtn = find.byKey(const Key('confirm_enroll_btn'));
      expect(enrollBtn, findsOneWidget);
      await tester.ensureVisible(enrollBtn);
      await tester.pumpAndSettle();
      await tester.tap(enrollBtn);
      await tester.pumpAndSettle();

      expect(enrolled, isTrue);
    });

    testWidgets('StudentImagesView renders stats, search toolbar, and card gallery', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: StudentImagesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('معرض الصور المرجعية والبصمة الحيوية للطلاب'), findsOneWidget);
      expect(find.text('إجمالي الطلاب بالمعرض'), findsOneWidget);
      expect(find.text('صور معتمدة ومطابقة'), findsOneWidget);
      expect(find.text('أحمد محمد العولقي'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_images_input')), 'بلال');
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
