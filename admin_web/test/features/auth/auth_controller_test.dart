import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/core/auth/auth_state.dart';
import 'package:admin_web/features/auth/auth_controller.dart';
import 'package:admin_web/features/auth/presentation/admin_login_view.dart';
import 'package:flutter/material.dart';

void main() {
  group('AuthController Tests', () {
    late AdminAuthState authState;
    late AuthController controller;

    setUp(() {
      authState = AdminAuthState();
      authState.logout();
      controller = AuthController(authState: authState);
    });

    test('AuthController initializes with default state', () {
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.successMessage, isNull);
      expect(controller.isAuthenticated, isFalse);
    });

    test('login with demo mode sets authenticated state and success message', () async {
      final success = await controller.login(
        username: 'admin@university.edu.ye',
        password: 'Admin@123456',
        isDemoMode: true,
      );

      expect(success, isTrue);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.successMessage, equals('تم تسجيل الدخول بنجاح'));
      expect(controller.errorMessage, isNull);
    });

    test('clearMessages resets errorMessage and successMessage', () async {
      await controller.login(
        username: 'admin',
        password: 'pass',
        isDemoMode: true,
      );
      expect(controller.successMessage, isNotNull);

      controller.clearMessages();
      expect(controller.successMessage, isNull);
      expect(controller.errorMessage, isNull);
    });

    test('logout resets authState and clears messages', () async {
      await controller.login(
        username: 'admin',
        password: 'pass',
        isDemoMode: true,
      );
      expect(controller.isAuthenticated, isTrue);

      await controller.logout();
      expect(controller.isAuthenticated, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.successMessage, isNull);
    });
  });

  group('AdminLoginView Widget Tests', () {
    testWidgets('AdminLoginView renders form inputs and buttons in Arabic RTL', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AdminLoginView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تسجيل الدخول - لوحة العمادة'), findsOneWidget);
      expect(find.text('اسم المستخدم / البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('دخول تجريبي سريع'), findsOneWidget);
    });
  });
}
