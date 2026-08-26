import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/app.dart';

void main() {
  testWidgets('AttendanceApp Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AttendanceApp());
    await tester.pumpAndSettle();

    // Verify that the activation screen is presented.
    expect(find.text('تفعيل الجهاز الجامعي'), findsOneWidget);
    expect(find.text('تفعيل وتوثيق الجهاز'), findsOneWidget);
  });
}
