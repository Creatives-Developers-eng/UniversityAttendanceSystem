import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/core/audit/admin_web_ui_ux_audit_report.dart';

/// Task 27: UI/UX Final Design System Compliance Audit Test Suite
void main() {
  group('Task 27: UI/UX Final Audit Tests', () {
    test('UI/UX Compliance: Zero Emojis used across all source files in lib/', () {
      final emojiRegex = RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);
      final libDir = Directory('lib');
      final violations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');

          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            final trimmed = line.trim();

            if (!trimmed.startsWith('//') && !trimmed.startsWith('/*') && !trimmed.startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                violations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      expect(violations, isEmpty, reason: 'Found raw emojis used in UI code: $violations');
    });

    test('Architecture Scope Audit: Zero Prohibited cross-module imports in lib/', () {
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

      expect(violations, isEmpty, reason: 'Found prohibited cross-module imports: $violations');
    });

    test('Design Tokens Audit: AdminTheme enforces Material 3 and curated color tokens', () {
      final theme = AdminTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AdminTheme.primary);
      expect(theme.scaffoldBackgroundColor, AdminTheme.background);
      expect(AdminTheme.radiusLG, 16.0);
      expect(AdminTheme.spacingMD, 16.0);
    });

    test('AdminWebUIUXAuditReport produces 100% compliance audit certificate', () {
      final report = AdminWebUIUXAuditReport.evaluate(
        noEmojisInUi: true,
        material3ThemeActive: true,
        cairoTypographyActive: true,
        rtlDirectionActive: true,
        fiveSystemStatesCovered: true,
        responsiveLayoutsVerified: true,
      );

      expect(report.isFullyApproved, isTrue);
      expect(report.compliancePercentage, 100.0);
      expect(report.failedItems, 0);
      expect(report.passedItems, 6);
    });
  });
}
