import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/features/delegates/presentation/delegates_view.dart';

void main() {
  group('Delegates View Tests', () {
    testWidgets('Renders DelegatesView correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DelegatesView(),
          ),
        ),
      );

      // Should show the title
      expect(find.text('إدارة المناديب وتعيينهم'), findsOneWidget);
      expect(find.text('تعيين مندوب جديد'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      
      // Should show DataTable
      expect(find.byType(DataTable), findsOneWidget);
      
      // Should show initial mock data
      expect(find.text('محمد خالد'), findsOneWidget);
      expect(find.text('عبدالله صالح'), findsOneWidget);
    });
  });
}
