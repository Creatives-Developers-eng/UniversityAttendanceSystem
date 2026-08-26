import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/auth/auth_controller.dart';
import 'package:admin_web/features/auth/admin_login_view.dart';

/// Task 04: Admin Auth & Session Guard Automated Test Suite
void main() {
  group('Task 04: Admin Auth & Session Guard Tests', () {
    test('AuthController validates inputs, logs in admin, and manages permissions', () async {
      final authController = AuthController();
      expect(authController.isAuthenticated, isFalse);
      expect(authController.currentUser, isNull);

      // 1. Empty email/password validation failure
      final emptyResult = await authController.login(email: '', password: '');
      expect(emptyResult, isFalse);
      expect(authController.errorMessage, isNotNull);
      expect(authController.isAuthenticated, isFalse);

      // 2. Successful Login
      final successResult = await authController.login(
        email: 'admin@university.edu',
        password: 'AdminPassword123',
      );
      expect(successResult, isTrue);
      expect(authController.isAuthenticated, isTrue);
      expect(authController.currentUser, isNotNull);
      expect(authController.currentUser!.email, 'admin@university.edu');
      expect(authController.currentUser!.token.isNotEmpty, isTrue);

      // 3. Permission checks
      expect(authController.hasPermission('VIEW_DASHBOARD'), isTrue);
      expect(authController.hasPermission('MANAGE_DEPARTMENTS'), isTrue);

      // 4. Logout
      await authController.logout();
      expect(authController.isAuthenticated, isFalse);
      expect(authController.currentUser, isNull);
    });

    testWidgets('AdminLoginView renders form components and validates inputs', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final authController = AuthController();
      bool loginTriggered = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: AdminLoginView(
            authController: authController,
            onLoginSuccess: () {
              loginTriggered = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check header and form elements
      expect(find.text('نظام الحضور الجامعي الذكي'), findsOneWidget);
      expect(find.text('بوابة تسجيل الدخول المركزية للعمادة وإدارة النظام'), findsOneWidget);
      expect(find.byKey(const Key('email_input')), findsOneWidget);
      expect(find.byKey(const Key('password_input')), findsOneWidget);
      expect(find.byKey(const Key('login_submit_btn')), findsOneWidget);

      // Clear email and test validation
      await tester.enterText(find.byKey(const Key('email_input')), '');
      await tester.tap(find.byKey(const Key('login_submit_btn')));
      await tester.pumpAndSettle();

      expect(find.text('يرجى إدخال البريد الإلكتروني'), findsOneWidget);

      // Enter valid credentials and submit
      await tester.enterText(find.byKey(const Key('email_input')), 'admin@university.edu');
      await tester.enterText(find.byKey(const Key('password_input')), 'Admin@2026');
      await tester.tap(find.byKey(const Key('login_submit_btn')));
      await tester.pumpAndSettle();

      expect(loginTriggered, isTrue);
    });

    testWidgets('AdminLoginView toggles password visibility', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const AdminLoginView(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially password visibility toggle icon is visibility_outlined
      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

      // Tap toggle
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });

    test('Architecture Scope Audit: No prohibited imports in admin_web', () {
      final libDir = Directory('lib');
      final prohibitedImports = ['mobile_app/', 'backend/', 'local_server/'];

      final violations = <String>[];
      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          for (final line in content.split('\n')) {
            final trimmed = line.trim();
            if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
              for (final prohibited in prohibitedImports) {
                if (trimmed.contains(prohibited)) {
                  violations.add('${file.path}: $trimmed');
                }
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Prohibited imports found: $violations');
    });

    test('UI/UX Compliance: No emojis used as icons in UI source files', () {
      final emojiRegex = RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);
      final libDir = Directory('lib');
      final violations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');
          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            if (!line.trim().startsWith('//') && !line.trim().startsWith('/*') && !line.trim().startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                violations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Emojis found in source code: $violations');
    });
  });
}
