import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';
import 'package:admin_web/core/auth/auth_state.dart';
import 'package:admin_web/features/auth/presentation/login_page.dart';

void main() {
  testWidgets('AdminWebApp builds without crashing and shows login', (WidgetTester tester) async {
    AdminAuthState.instance.logout();
    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();
    expect(find.byType(AdminLoginPage), findsOneWidget);
  });
}
