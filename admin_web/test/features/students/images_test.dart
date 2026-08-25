import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/students/images/student_images_view.dart';
import 'package:admin_web/features/students/images/widgets/image_quality_badge.dart';

void main() {
  group('Student Images View Tests', () {
    testWidgets('Renders StudentImagesView correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentImagesView(),
          ),
        ),
      );

      // Should show the title
      expect(find.text('الصور المرجعية للطلاب'), findsOneWidget);
      expect(find.text('تحديث القائمة'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('Renders ImageQualityBadge states correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ImageQualityBadge(quality: ImageQuality.excellent),
                ImageQualityBadge(quality: ImageQuality.acceptable),
                ImageQualityBadge(quality: ImageQuality.poor),
                ImageQualityBadge(quality: ImageQuality.missing),
              ],
            ),
          ),
        ),
      );

      expect(find.text('ممتازة'), findsOneWidget);
      expect(find.text('مقبولة'), findsOneWidget);
      expect(find.text('ضعيفة'), findsOneWidget);
      expect(find.text('غير متوفرة'), findsOneWidget);
    });
  });
}
