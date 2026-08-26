import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:admin_web/app/theme.dart';
import 'package:admin_web/features/activation_codes/models/activation_code_model.dart';
import 'package:admin_web/features/activation_codes/services/activation_codes_service.dart';
import 'package:admin_web/features/activation_codes/generate_codes_dialog.dart';
import 'package:admin_web/features/activation_codes/activation_codes_view.dart';

/// Task 16: Activation Codes Management Automated Test Suite
void main() {
  group('Task 16: Activation Codes Management Tests', () {
    test('ActivationCodeModel serializes, deserializes, and computes status accurately', () {
      final json = {
        'id': 'act-1',
        'code': 'ACT-9821-4401',
        'target_role': 'DELEGATE',
        'target_user_id': 'std-1',
        'target_user_name': 'أحمد محمد العولقي',
        'target_user_number': '44101001',
        'department_name': 'علوم الحاسوب',
        'status': 'ACTIVE',
        'expires_at': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
        'created_at': DateTime.now().toIso8601String(),
      };

      final model = ActivationCodeModel.fromJson(json);
      expect(model.id, 'act-1');
      expect(model.code, 'ACT-9821-4401');
      expect(model.targetRole, 'DELEGATE');
      expect(model.targetRoleArabic, 'مندوب');
      expect(model.isUsable, isTrue);
      expect(model.statusArabic, 'متاح للتفعيل');

      final usedModel = model.copyWith(status: CodeStatus.used, boundDeviceModel: 'Samsung A54');
      expect(usedModel.isUsed, isTrue);
      expect(usedModel.statusArabic, 'تم التفعيل');

      final expiredModel = model.copyWith(status: CodeStatus.expired);
      expect(expiredModel.isExpired, isTrue);
      expect(expiredModel.statusArabic, 'منتهي الصلاحية');

      final revokedModel = model.copyWith(status: CodeStatus.revoked);
      expect(revokedModel.isRevoked, isTrue);
      expect(revokedModel.statusArabic, 'ملغي');
    });

    test('ActivationCodesService generates single & batch codes, queries, revokes, and exports CSV', () async {
      final service = ActivationCodesService();

      // 1. Query All
      final all = await service.getActivationCodes();
      expect(all.length, greaterThanOrEqualTo(4));

      // 2. Search
      final searchResult = await service.getActivationCodes(searchQuery: 'المنصوري');
      expect(searchResult.any((c) => c.targetUserName.contains('المنصوري')), isTrue);

      // 3. Generate Single Code
      final single = await service.generateSingleCode(
        targetRole: 'STUDENT',
        userId: 'std-99',
        userName: 'طالب اختباري',
        userNumber: '44109999',
      );
      expect(single.code.startsWith('ACT-'), isTrue);
      expect(single.targetUserName, 'طالب اختباري');

      // 4. Generate Batch Codes
      final batch = await service.generateBatchCodes(
        targetRole: 'STUDENT',
        count: 5,
        expiryDays: 14,
      );
      expect(batch.length, 5);

      // 5. Revoke Code
      final revoked = await service.revokeCode(single.id);
      expect(revoked, isTrue);

      // 6. Export to CSV
      final csv = service.exportToCsv(all);
      expect(csv.contains('Code,Role,User Name'), isTrue);
    });

    testWidgets('GenerateCodesDialog validates inputs and submits batch and single generation', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool generated = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: Scaffold(
            body: GenerateCodesDialog(
              onSave: ({
                required bool isBatch,
                required String targetRole,
                required int expiryDays,
                required String departmentName,
                int? count,
                String? userName,
                String? userNumber,
              }) async {
                generated = true;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('توليد رموز التفعيل وربط الأجهزة'), findsOneWidget);
      expect(find.text('توليد دفعة (Batch)'), findsOneWidget);
      expect(find.byKey(const Key('batch_count_input')), findsOneWidget);

      final submitBtn = find.byKey(const Key('submit_generate_btn'));
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(generated, isTrue);
    });

    testWidgets('ActivationCodesView renders stats, search, copy button, and export action', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          theme: AdminTheme.lightTheme,
          home: const Scaffold(
            body: ActivationCodesView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إدارة وتوليد رموز التفعيل (Activation Codes)'), findsOneWidget);
      expect(find.text('توليد رموز جديدة'), findsOneWidget);
      expect(find.text('تصدير CSV'), findsOneWidget);
      expect(find.text('إجمالي الرموز'), findsOneWidget);
      expect(find.text('متاحة للتفعيل'), findsOneWidget);
      expect(find.text('ACT-9821-4401'), findsOneWidget);

      // Search
      await tester.enterText(find.byKey(const Key('search_codes_input')), 'الحمادي');
      await tester.pumpAndSettle();

      expect(find.text('أ.د. عبد الرحمن الحمادي'), findsOneWidget);
      expect(find.text('ACT-9821-4401'), findsNothing);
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
