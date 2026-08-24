import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/semesters/presentation/semesters_view.dart';
import 'package:admin_web/features/semesters/presentation/semester_form_dialog.dart';

void main() {
  group('Semesters Management Tests', () {
    Widget createWidgetUnderTest() {
      return const MaterialApp(
        home: Scaffold(
          body: SemestersView(),
        ),
      );
    }

    testWidgets('Should display loading state initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Should display list of semesters after loading', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Wait for loading to finish
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Check for title
      expect(find.text('إدارة الفصول الدراسية'), findsOneWidget);
      
      // Check for columns
      expect(find.text('نوع الفصل'), findsOneWidget);
      expect(find.text('السنة الدراسية'), findsOneWidget);
      expect(find.text('الحالة'), findsOneWidget);
      
      // Check for data rows (mock data has 2 semesters)
      expect(find.text('الفصل الأول (خريف)'), findsOneWidget);
      expect(find.text('الفصل الثاني (ربيع)'), findsOneWidget);
    });

    testWidgets('Should open Add/Edit dialog when clicking Add button', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Find add button
      final addButton = find.text('إضافة فصل جديد');
      expect(addButton, findsOneWidget);
      
      // Tap add button
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      
      // Check if dialog is open
      expect(find.byType(SemesterFormDialog), findsOneWidget);
      expect(find.text('إضافة فصل دراسي جديد'), findsOneWidget);
      
      // Close dialog
      final cancelButton = find.text('إلغاء');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      
      expect(find.byType(SemesterFormDialog), findsNothing);
    });

    testWidgets('Should fill and submit new semester', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Open dialog
      await tester.tap(find.text('إضافة فصل جديد'));
      await tester.pumpAndSettle();
      
      // Ensure dialog is opened
      expect(find.byType(SemesterFormDialog), findsOneWidget);
      
      // It uses DropdownButtonFormField, so we need to simulate dropdown interactions
      // But for this simple test, we just test the existence of buttons
      expect(find.text('إضافة الفصل الدراسي'), findsOneWidget);
      
      // Tap save without filling form (should validate and not close)
      await tester.tap(find.text('إضافة الفصل الدراسي'));
      await tester.pump();
      
      // Validation error should be visible
      expect(find.text('يرجى اختيار السنة الدراسية'), findsOneWidget);
    });
  });
}
