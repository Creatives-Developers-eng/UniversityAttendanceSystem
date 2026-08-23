import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';
import 'package:admin_web/app/responsive_layout.dart';

void main() {
  testWidgets('AdminWebApp renders ResponsiveLayout correctly in Arabic RTL', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();

    expect(find.byType(ResponsiveLayout), findsOneWidget);
    expect(find.text('نظرة عامة على النظام'), findsOneWidget);
    expect(find.text('مرحباً بك في لوحة الإدارة المركزية للجامعة'), findsOneWidget);
  });
}
