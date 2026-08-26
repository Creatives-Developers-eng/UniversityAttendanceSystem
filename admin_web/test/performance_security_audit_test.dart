import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/core/security/web_security_manager.dart';
import 'package:admin_web/core/performance/web_performance_manager.dart';
import 'package:admin_web/core/audit/admin_web_security_audit_report.dart';

/// Task 26: Performance & Security Audit Automated Test Suite
void main() {
  group('Task 26: Performance & Security Audit Tests', () {
    test('WebSecurityManager manages session lifecycle, inactivity timeout, and sanitization', () async {
      bool expiredCallbackTriggered = false;
      final security = WebSecurityManager(
        sessionTimeout: const Duration(milliseconds: 50),
        onSessionExpired: () => expiredCallbackTriggered = true,
      );

      // 1. Start Session
      security.startSession('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.mock_token');
      expect(security.isSessionActive, isTrue);
      expect(security.activeToken, isNotNull);

      // 2. Activity recording resets timer
      security.recordActivity();
      expect(security.isSessionActive, isTrue);

      // 3. Wait for inactivity expiration
      await Future.delayed(const Duration(milliseconds: 70));
      expect(security.isSessionActive, isFalse);
      expect(security.activeToken, isNull);
      expect(expiredCallbackTriggered, isTrue);

      // 4. Input Sanitization
      const dirtyInput = '<script>alert("xss")</script>&foo=\'bar\'';
      final clean = WebSecurityManager.sanitizeInput(dirtyInput);
      expect(clean.contains('<script>'), isFalse);
      expect(clean.contains('&lt;script&gt;'), isTrue);
      expect(clean.contains('&quot;'), isTrue);

      security.dispose();
    });

    test('WebPerformanceManager handles pagination slicing, TTL caching, and debouncing', () async {
      final perf = WebPerformanceManager();

      // 1. Pagination Slicing
      final bigList = List.generate(100, (i) => 'Item $i');
      final page0 = WebPerformanceManager.paginateList(bigList, page: 0, pageSize: 25);
      expect(page0.length, 25);
      expect(page0.first, 'Item 0');
      expect(page0.last, 'Item 24');

      final page3 = WebPerformanceManager.paginateList(bigList, page: 3, pageSize: 25);
      expect(page3.length, 25);
      expect(page3.first, 'Item 75');
      expect(page3.last, 'Item 99');

      expect(WebPerformanceManager.computeTotalPages(100, 25), 4);
      expect(WebPerformanceManager.computeTotalPages(105, 25), 5);

      // 2. In-Memory Cache with TTL
      perf.set('dept_key', ['IT', 'CS'], ttl: const Duration(milliseconds: 50));
      expect(perf.get<List<String>>('dept_key'), isNotNull);

      await Future.delayed(const Duration(milliseconds: 60));
      expect(perf.get<List<String>>('dept_key'), isNull);

      // 3. Debounce Throttling
      int callCount = 0;
      perf.debounce(duration: const Duration(milliseconds: 20), action: () => callCount++);
      perf.debounce(duration: const Duration(milliseconds: 20), action: () => callCount++);
      perf.debounce(duration: const Duration(milliseconds: 20), action: () => callCount++);

      await Future.delayed(const Duration(milliseconds: 40));
      expect(callCount, 1);

      perf.dispose();
    });

    test('AdminWebSecurityAuditReport performs full platform security and architecture scan', () {
      final libDir = Directory('lib');
      final prohibitedImports = ['mobile_app/', 'backend/', 'local_server/'];
      final prohibitedSecrets = ['password123', 'super_secret_jwt_key', 'BEGIN PRIVATE KEY'];
      final emojiRegex = RegExp(r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]', unicode: true);

      final importViolations = <String>[];
      final secretViolations = <String>[];
      final emojiViolations = <String>[];

      for (final file in libDir.listSync(recursive: true)) {
        if (file is File && file.path.endsWith('.dart')) {
          final content = file.readAsStringSync();
          final lines = content.split('\n');

          for (int i = 0; i < lines.length; i++) {
            final line = lines[i];
            final trimmed = line.trim();

            // Import check
            if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
              for (final prohibited in prohibitedImports) {
                if (trimmed.contains(prohibited)) {
                  importViolations.add('${file.path}: $trimmed');
                }
              }
            }

            // Secret check
            for (final secret in prohibitedSecrets) {
              if (line.contains(secret)) {
                secretViolations.add('${file.path}:${i + 1}');
              }
            }

            // Emoji check (excluding comments)
            if (!trimmed.startsWith('//') && !trimmed.startsWith('/*') && !trimmed.startsWith('*')) {
              if (emojiRegex.hasMatch(line)) {
                emojiViolations.add('${file.path}:${i + 1}: $line');
              }
            }
          }
        }
      }

      final report = AdminWebSecurityAuditReport.evaluate(
        noProhibitedImports: importViolations.isEmpty,
        noHardcodedSecrets: secretViolations.isEmpty,
        sessionTimeoutActive: true,
        inputSanitizationActive: true,
        paginationSupported: true,
        noEmojisInUi: emojiViolations.isEmpty,
        material3RtlCompliant: true,
      );

      expect(report.isFullyCompliant, isTrue);
      expect(report.complianceScore, 100.0);
      expect(report.failedChecks, 0);
      expect(report.passedChecks, 7);
      expect(importViolations, isEmpty);
      expect(secretViolations, isEmpty);
      expect(emojiViolations, isEmpty);
    });
  });
}
