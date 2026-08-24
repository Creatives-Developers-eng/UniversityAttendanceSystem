import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/sections/presentation/sections_list_view.dart';
import 'package:admin_web/features/sections/presentation/section_form_dialog.dart';

void main() {
  group('Sections Management Tests', () {
    Widget createWidgetUnderTest() {
      return const MaterialApp(
        home: Scaffold(
          body: SectionsListView(),
        ),
      );
    }

    testWidgets('Should display loading state initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Should display list of sections after loading', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Wait for loading to finish
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Check for title
      expect(find.text('إدارة الشعب الدراسية'), findsOneWidget);
      
      // Check for columns
      expect(find.text('رقم الشعبة'), findsOneWidget);
      expect(find.text('النوع'), findsOneWidget);
      expect(find.text('المقرر الدراسي'), findsOneWidget);
      
      // Check for data rows (mock data)
      expect(find.text('S1'), findsOneWidget);
      expect(find.text('LAB-1'), findsOneWidget);
      
      // Test search
      await tester.enterText(find.byType(TextField), 'LAB-1');
      await tester.pumpAndSettle();
      
      expect(find.text('S1'), findsNothing);
      expect(find.text('LAB-1'), findsWidgets);
    });

    testWidgets('Should filter by section type', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      expect(find.text('S1'), findsOneWidget);
      expect(find.text('LAB-1'), findsOneWidget);
      
      // Open dropdown and select 'الشعب العملية'
      await tester.tap(find.text('الكل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الشعب العملية').last);
      await tester.pumpAndSettle();
      
      expect(find.text('S1'), findsNothing); // Theoretical
      expect(find.text('LAB-1'), findsOneWidget); // Practical
    });

    testWidgets('Should open Add/Edit dialog when clicking Add button', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Find add button
      final addButton = find.text('إضافة شعبة جديدة').first;
      expect(addButton, findsOneWidget);
      
      // Tap add button
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      
      // Check if dialog is open
      expect(find.byType(SectionFormDialog), findsOneWidget);
      expect(find.text('إضافة شعبة جديدة'), findsWidgets);
      
      // Close dialog
      final cancelButton = find.text('إلغاء');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      
      expect(find.byType(SectionFormDialog), findsNothing);
    });

    testWidgets('Should validate form fields on empty submit', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Open dialog
      await tester.tap(find.text('إضافة شعبة جديدة').first);
      await tester.pumpAndSettle();
      
      // Clear section number field
      await tester.enterText(find.byType(TextFormField).first, '');
      
      // Submit
      await tester.tap(find.text('إضافة الشعبة'));
      await tester.pump();
      
      // Validation error should be visible
      expect(find.text('يرجى إدخال رقم الشعبة'), findsOneWidget);
    });
  });
}
