import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/teachers/presentation/teachers_list_view.dart';
import 'package:admin_web/features/teachers/presentation/widgets/teacher_role_badge.dart';

void main() {
  group('Teachers List View Tests', () {
    testWidgets('Renders TeachersListView correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: TeachersListView(),
          ),
        ),
      );

      // Should show the title
      expect(find.text('إدارة الكادر التدريسي'), findsOneWidget);
      expect(find.text('إضافة أستاذ جديد'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      
      // Should show DataTable
      expect(find.byType(DataTable), findsOneWidget);
    });

    testWidgets('Renders TeacherRoleBadge states correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TeacherRoleBadge(role: TeacherRole.theoretical),
                TeacherRoleBadge(role: TeacherRole.practical),
              ],
            ),
          ),
        ),
      );

      expect(find.text('نظري'), findsOneWidget);
      expect(find.text('عملي'), findsOneWidget);
    });
  });
}
