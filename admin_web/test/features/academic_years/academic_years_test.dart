import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/academic_years/presentation/academic_years_list_view.dart';
import 'package:admin_web/features/academic_years/presentation/academic_year_form_dialog.dart';

void main() {
  group('Academic Years Management Tests', () {
    Widget createWidgetUnderTest() {
      return const MaterialApp(
        home: Scaffold(
          body: AcademicYearsListView(),
        ),
      );
    }

    testWidgets('Should display loading state initially', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('Should display list of academic years after loading', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      
      // Wait for mock data to load
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.text('السنوات الدراسية'), findsOneWidget);
      expect(find.text('2023-2024'), findsOneWidget);
      expect(find.text('2024-2025'), findsOneWidget);
    });

    testWidgets('Should open Add/Edit dialog when clicking Add button', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      final addButton = find.text('إضافة سنة دراسية');
      expect(addButton, findsOneWidget);

      await tester.tap(addButton);
      await tester.pumpAndSettle();

      expect(find.byType(AcademicYearFormDialog), findsOneWidget);
      expect(find.text('إضافة سنة دراسية جديدة'), findsOneWidget);
    });

    testWidgets('Should fill and submit new academic year', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      await tester.tap(find.text('إضافة سنة دراسية'));
      await tester.pumpAndSettle();

      // Enter Year Name
      await tester.enterText(find.byType(TextFormField).first, '2025-2026');

      // Note: We skip complex date picker interaction in basic widget tests 
      // and test the validation logic when dates are missing
      
      final submitButton = find.text('إضافة السنة الدراسية');
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      
      // Should show error because dates are missing
      expect(find.text('يرجى تحديد تواريخ البداية والنهاية للسنة الدراسية'), findsOneWidget);
    });
  });
}
