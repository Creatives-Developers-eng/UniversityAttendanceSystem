import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/students/import/student_import_view.dart';
import 'package:admin_web/features/students/import/import_preview_table.dart';

void main() {
  group('Student Import View Tests', () {
    testWidgets('Renders Stepper and first step correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentImportView(),
          ),
        ),
      );

      // Should show the title
      expect(find.text('استيراد الطلاب بالدفعات'), findsOneWidget);
      
      // Should show the stepper steps
      expect(find.text('رفع الملف'), findsOneWidget);
      expect(find.text('المعاينة والتحقق'), findsOneWidget);
      expect(find.text('النتائج'), findsOneWidget);

      // Should show upload instructions
      expect(find.text('اختر ملف CSV لرفعه'), findsOneWidget);
    });

    testWidgets('ImportPreviewTable shows parsed data correctly', (WidgetTester tester) async {
      final mockData = [
        ['الرقم الجامعي', 'اسم الطالب', 'البريد الإلكتروني'],
        ['2024001', 'أحمد محمد', 'ahmed@test.com'],
        ['', 'بدون رقم', 'no-num@test.com'], // Has Error
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImportPreviewTable(csvData: mockData),
          ),
        ),
      );

      // Headers
      expect(find.text('الرقم الجامعي'), findsOneWidget);
      
      // Data
      expect(find.text('2024001'), findsOneWidget);
      expect(find.text('أحمد محمد'), findsOneWidget);
      expect(find.text('بدون رقم'), findsOneWidget);
    });
    
    testWidgets('ImportPreviewTable handles empty data', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ImportPreviewTable(csvData: []),
          ),
        ),
      );

      expect(find.text('الملف فارغ'), findsOneWidget);
    });
  });
}
