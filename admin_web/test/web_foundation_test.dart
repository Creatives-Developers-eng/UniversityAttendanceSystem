import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/app.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/app/responsive_layout.dart';

/// Task 01: Web Foundation & Responsive Layout Automated Test Suite
void main() {
  group('Task 01: Web Foundation & Responsive Layout Tests', () {
    test('AdminTheme has Material 3 enabled and valid tokens', () {
      final theme = AdminTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.primaryColor, AdminTheme.primary);

      // Verify 5 system states colors exist and are non-null
      expect(AdminTheme.success, isNotNull);
      expect(AdminTheme.error, isNotNull);
      expect(AdminTheme.warning, isNotNull);
      expect(AdminTheme.info, isNotNull);
      expect(AdminTheme.neutral, isNotNull);

      // Verify Spacing and Radius tokens
      expect(AdminTheme.spacingMD, 16.0);
      expect(AdminTheme.radiusLG, 16.0);
    });

    testWidgets('ResponsiveLayout switches correctly across breakpoints', (tester) async {
      const desktopKey = Key('desktop-view');
      const tabletKey = Key('tablet-view');
      const mobileKey = Key('mobile-view');

      Widget buildTestable(Size size) {
        return MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: size),
            child: const ResponsiveLayout(
              desktopView: SizedBox(key: desktopKey),
              tabletView: SizedBox(key: tabletKey),
              mobileView: SizedBox(key: mobileKey),
            ),
          ),
        );
      }

      // 1. Desktop View (1440 x 900)
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(buildTestable(const Size(1440, 900)));
      expect(find.byKey(desktopKey), findsOneWidget);
      expect(find.byKey(tabletKey), findsNothing);
      expect(find.byKey(mobileKey), findsNothing);

      // 2. Tablet View (900 x 600)
      tester.view.physicalSize = const Size(900, 600);
      await tester.pumpWidget(buildTestable(const Size(900, 600)));
      expect(find.byKey(tabletKey), findsOneWidget);
      expect(find.byKey(desktopKey), findsNothing);
      expect(find.byKey(mobileKey), findsNothing);

      // 3. Mobile View (500 x 800)
      tester.view.physicalSize = const Size(500, 800);
      await tester.pumpWidget(buildTestable(const Size(500, 800)));
      expect(find.byKey(mobileKey), findsOneWidget);
      expect(find.byKey(desktopKey), findsNothing);
      expect(find.byKey(tabletKey), findsNothing);

      // Reset
      addTearDown(tester.view.resetPhysicalSize);
    });

    testWidgets('AdminWebApp renders root with Arabic RTL and Theme', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const AdminWebApp());
      await tester.pumpAndSettle();

      // Check App Title and Navigation
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('نظام الحضور الذكي'), findsWidgets);
      expect(find.text('لوحة المؤشرات'), findsWidgets);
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
            // Allow emojis only in comments if any, but not in widget texts or icon declarations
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
