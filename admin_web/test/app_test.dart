import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';
import 'package:admin_web/app/responsive_layout.dart';
import 'package:admin_web/core/auth/auth_state.dart';
import 'package:admin_web/features/auth/presentation/admin_login_view.dart';

void main() {
  testWidgets('AdminWebApp renders AdminLoginView when unauthenticated', (WidgetTester tester) async {
    AdminAuthState.instance.logout();
    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();

    expect(find.byType(AdminLoginView), findsOneWidget);
    expect(find.text('تسجيل الدخول - لوحة العمادة'), findsOneWidget);
  });

  testWidgets('AdminWebApp renders ResponsiveLayout correctly when authenticated', (WidgetTester tester) async {
    AdminAuthState.instance.login(token: 'mock_jwt_token');
    await tester.pumpWidget(const AdminWebApp());
    await tester.pumpAndSettle();

    expect(find.byType(ResponsiveLayout), findsOneWidget);
    expect(find.text('نظرة عامة على النظام'), findsOneWidget);
    expect(find.text('مرحباً بك في لوحة الإدارة المركزية للجامعة'), findsOneWidget);
  });
}
