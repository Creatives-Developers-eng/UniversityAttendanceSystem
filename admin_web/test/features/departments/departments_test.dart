import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/departments/presentation/departments_list_view.dart';
import 'package:admin_web/features/departments/presentation/department_form_dialog.dart';

void main() {
  group('Departments Management Tests', () {
    testWidgets('DepartmentsListView renders Loading State initially', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DepartmentsListView(),
          ),
        ),
      );

      // Initially it should show a loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for mock timer to complete to avoid pending timer exception
      await tester.pumpAndSettle(const Duration(seconds: 2));
    });

    testWidgets('DepartmentsListView renders Success State with Mock Data', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DepartmentsListView(),
          ),
        ),
      );

      // Wait for mock data to load
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Should show the Data Table
      expect(find.byType(PaginatedDataTable), findsOneWidget);
      // Should show the title
      expect(find.text('إدارة الأقسام الأكاديمية'), findsOneWidget);
      // Should find at least one mock data text
      expect(find.text('علوم الحاسوب'), findsOneWidget);
    });

    testWidgets('DepartmentFormDialog renders correctly for Add Mode', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DepartmentFormDialog(),
          ),
        ),
      );

      // Should show Add specific text
      expect(find.text('إضافة قسم جديد'), findsOneWidget);
      expect(find.text('إضافة القسم'), findsOneWidget); // Button text
      expect(find.byType(TextFormField), findsNWidgets(2)); // Code and Name fields
    });

    testWidgets('DepartmentFormDialog renders correctly for Edit Mode', (WidgetTester tester) async {
      final mockDept = {
        'id': '1',
        'code': 'CS',
        'name': 'علوم الحاسوب',
        'is_active': true,
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DepartmentFormDialog(initialData: mockDept),
          ),
        ),
      );

      // Should show Edit specific text
      expect(find.text('تعديل القسم الأكاديمي'), findsOneWidget);
      expect(find.text('حفظ التعديلات'), findsOneWidget); // Button text
      expect(find.text('CS'), findsOneWidget); // Code field initialized
      expect(find.text('علوم الحاسوب'), findsOneWidget); // Name field initialized
    });
  });
}
