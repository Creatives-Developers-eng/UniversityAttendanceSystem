import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/students/presentation/students_list_view.dart';
import 'package:admin_web/features/students/presentation/student_details_dialog.dart';

void main() {
  group('Students Management Tests', () {
    Widget createWidgetUnderTest() {
      return const MaterialApp(
        home: Scaffold(
          body: StudentsListView(),
        ),
      );
    }

    testWidgets('Should display loading state initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Should display list of students after loading', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      expect(find.text('إدارة حسابات الطلاب'), findsOneWidget);
      expect(find.text('أواب النزيلي'), findsOneWidget);
      expect(find.text('مشعل الحاج'), findsOneWidget);
      
      // Check for search
      await tester.enterText(find.byType(TextField), 'أواب');
      await tester.pumpAndSettle();
      
      expect(find.text('مشعل الحاج'), findsNothing);
      expect(find.text('أواب النزيلي'), findsWidgets); // using findsWidgets to avoid multiple matches with input text
    });

    testWidgets('Should filter by account state', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Select Suspended (موقوف)
      await tester.tap(find.text('جميع الحالات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('موقوف').last);
      await tester.pumpAndSettle();
      
      expect(find.text('أواب النزيلي'), findsNothing); // Active
      expect(find.text('مشعل الحاج'), findsOneWidget); // Suspended
    });

    testWidgets('Should open student details dialog', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Tap view details icon for the first student
      final iconFinder = find.byIcon(Icons.visibility_rounded).first;
      await tester.ensureVisible(iconFinder);
      await tester.tap(iconFinder, warnIfMissed: false);
      await tester.pumpAndSettle();
      
      // Dialog should be visible
      expect(find.byType(StudentDetailsDialog), findsOneWidget);
      expect(find.text('awab@example.com'), findsOneWidget);
      
      // Should have 'إيقاف الحساب' because the first student is Active
      expect(find.text('إيقاف الحساب'), findsOneWidget);
      expect(find.text('إعادة تعيين الأجهزة المرتبطة'), findsOneWidget);
      
      // Tap close
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      
      expect(find.byType(StudentDetailsDialog), findsNothing);
    });
  });
}
