import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/courses/presentation/courses_list_view.dart';
import 'package:admin_web/features/courses/presentation/course_form_dialog.dart';

void main() {
  group('Courses Management Tests', () {
    Widget createWidgetUnderTest() {
      return const MaterialApp(
        home: Scaffold(
          body: CoursesListView(),
        ),
      );
    }

    testWidgets('Should display loading state initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Should display list of courses after loading', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Wait for loading to finish
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Check for title
      expect(find.text('إدارة المقررات والشعب'), findsOneWidget);
      
      // Check for columns
      expect(find.text('رمز المقرر'), findsOneWidget);
      expect(find.text('عنوان المقرر'), findsOneWidget);
      expect(find.text('القسم الأكاديمي'), findsOneWidget);
      expect(find.text('الساعات'), findsOneWidget);
      
      // Check for data rows (mock data)
      expect(find.text('CS101'), findsOneWidget);
      expect(find.text('مقدمة في علوم الحاسوب'), findsOneWidget);
      
      // Test search
      await tester.enterText(find.byType(TextField), 'IT201');
      await tester.pumpAndSettle();
      
      expect(find.text('CS101'), findsNothing);
      expect(find.text('IT201'), findsWidgets);
    });

    testWidgets('Should open Add/Edit dialog when clicking Add button', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Find add button
      final addButton = find.text('إضافة مقرر جديد').first;
      expect(addButton, findsOneWidget);
      
      // Tap add button
      await tester.tap(addButton);
      await tester.pumpAndSettle();
      
      // Check if dialog is open
      expect(find.byType(CourseFormDialog), findsOneWidget);
      expect(find.text('إضافة مقرر جديد'), findsWidgets);
      
      // Close dialog
      final cancelButton = find.text('إلغاء');
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      
      expect(find.byType(CourseFormDialog), findsNothing);
    });

    testWidgets('Should validate form fields on empty submit', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Open dialog
      await tester.tap(find.text('إضافة مقرر جديد').first);
      await tester.pumpAndSettle();
      
      // Clear fields just in case
      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await tester.enterText(find.byType(TextFormField).at(2), '');
      
      // Submit
      await tester.tap(find.text('إضافة المقرر'));
      await tester.pump();
      
      // Validation error should be visible
      expect(find.text('يرجى إدخال رمز المقرر'), findsOneWidget);
      expect(find.text('يرجى إدخال عنوان المقرر'), findsOneWidget);
      expect(find.text('مطلوب'), findsOneWidget); // For credit hours
    });
  });
}
