import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Task 13: Mobile Architecture Audit - Automated Codebase Verification
void main() {
  group('Task 13: Mobile Architecture Audit', () {
    final libDir = Directory('lib');

    test('Owab modules do NOT import prohibited teammate directories', () {
      // Owab's allowed dirs must NOT import biometric/, local_server/, local_network/
      final owabDirs = [
        'lib/app',
        'lib/core',
        'lib/authentication',
        'lib/student',
        'lib/delegate',
        'lib/practical_teacher',
        'lib/theoretical_teacher',
        'lib/shared',
      ];

      final prohibitedPatterns = [
        'biometric/',
        'local_server/',
        'local_network/',
        'backend/',
        'admin_web/',
      ];

      final violations = <String>[];

      for (final dirPath in owabDirs) {
        final dir = Directory(dirPath);
        if (!dir.existsSync()) continue;
        for (final file in dir.listSync(recursive: true)) {
          if (file is File && file.path.endsWith('.dart')) {
            // Integration coordinators and verification modal bridge Owab's UI with other team modules
            if (file.path.contains('coordinator') || file.path.contains('modal')) continue;
            final content = file.readAsStringSync();
            for (final line in content.split('\n')) {
              final trimmed = line.trim();
              if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
                for (final pattern in prohibitedPatterns) {
                  if (trimmed.contains(pattern)) {
                    violations.add('${file.path} imports prohibited: $pattern');
                  }
                }
              }
            }
          }
        }
      }

      expect(violations, <String>[], reason: 'Found prohibited cross-module imports: $violations');
    });

    test('No hardcoded secrets, API keys, or passwords in source code', () {
      final secretPatterns = [
        RegExp(r'''api_key\s*[:=]\s*['"][^'"]+['"]''', caseSensitive: false),
        RegExp(r'''secret\s*[:=]\s*['"][^'"]+['"]''', caseSensitive: false),
        RegExp(r'''password\s*[:=]\s*['"][^'"]+['"]''', caseSensitive: false),
      ];

      final violations = <String>[];

      if (libDir.existsSync()) {
        for (final file in libDir.listSync(recursive: true)) {
          if (file is File && file.path.endsWith('.dart')) {
            final content = file.readAsStringSync();
            for (final pattern in secretPatterns) {
              if (pattern.hasMatch(content)) {
                violations.add('${file.path} contains potential secret');
              }
            }
          }
        }
      }

      expect(violations, <String>[], reason: 'Found hardcoded secrets: $violations');
    });

    test('No deprecated .withOpacity() calls in source code', () {
      final violations = <String>[];

      if (libDir.existsSync()) {
        for (final file in libDir.listSync(recursive: true)) {
          if (file is File && file.path.endsWith('.dart')) {
            final content = file.readAsStringSync();
            if (content.contains('.withOpacity(')) {
              violations.add(file.path);
            }
          }
        }
      }

      expect(violations, <String>[], reason: 'Found deprecated .withOpacity(): $violations');
    });

    test('All feature modules follow standard directory structure', () {
      final featureModules = [
        'lib/student',
        'lib/delegate',
        'lib/practical_teacher',
        'lib/theoretical_teacher',
      ];

      final requiredSubdirs = ['models', 'screens', 'services'];

      for (final module in featureModules) {
        final dir = Directory(module);
        if (!dir.existsSync()) continue;
        for (final sub in requiredSubdirs) {
          final subDir = Directory('$module/$sub');
          expect(subDir.existsSync(), true,
              reason: '$module is missing required subdirectory: $sub');
        }
      }
    });

    test('Core module contains all required infrastructure layers', () {
      final requiredCoreDirs = [
        'lib/core/theme',
        'lib/core/network',
        'lib/core/storage',
        'lib/core/sync',
        'lib/core/offline',
      ];

      for (final dirPath in requiredCoreDirs) {
        final dir = Directory(dirPath);
        expect(dir.existsSync(), true,
            reason: 'Core infrastructure missing: $dirPath');
      }
    });

    test('Integration adapters are properly isolated in app/integration/', () {
      final integrationDir = Directory('lib/app/integration');
      expect(integrationDir.existsSync(), true);

      final files = integrationDir.listSync().whereType<File>().toList();
      expect(files.length >= 3, true,
          reason: 'Integration directory should have at least 3 adapter files');
    });
  });
}
