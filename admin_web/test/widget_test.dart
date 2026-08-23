import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';
import 'package:admin_web/app/responsive_layout.dart';

void main() {
  testWidgets('AdminWebApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();
    expect(find.byType(ResponsiveLayout), findsOneWidget);
  });
}
