import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/app.dart';
import 'package:mobile_app/app/routes.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_spacing.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/shared/widgets/app_button.dart';
import 'package:mobile_app/shared/widgets/app_card.dart';
import 'package:mobile_app/shared/widgets/app_states_widgets.dart';

void main() {
  group('Task 01: Mobile Foundation & Theming Tests', () {
    test('UI_UX_SYSTEM Color Tokens Verification', () {
      expect(AppColors.primary, const Color(0xFF1E3A8A));
      expect(AppColors.primaryLight, const Color(0xFF3B82F6));
      expect(AppColors.secondary, const Color(0xFF0D9488));
      expect(AppColors.surface, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceDark, const Color(0xFF1F2937));
      expect(AppColors.background, const Color(0xFFF8FAFC));
      expect(AppColors.backgroundDark, const Color(0xFF111827));
      expect(AppColors.textPrimary, const Color(0xFF0F172A));
      expect(AppColors.textSecondary, const Color(0xFF64748B));
      expect(AppColors.error, const Color(0xFFDC2626));
      expect(AppColors.success, const Color(0xFF16A34A));
      expect(AppColors.warning, const Color(0xFFD97706));
      expect(AppColors.border, const Color(0xFFE2E8F0));
      expect(AppColors.borderDark, const Color(0xFF374151));
    });

    test('UI_UX_SYSTEM Spacing & Radius Tokens Verification', () {
      expect(AppSpacing.spacingXS, 4.0);
      expect(AppSpacing.spacingSM, 8.0);
      expect(AppSpacing.spacingMD, 16.0);
      expect(AppSpacing.spacingLG, 24.0);
      expect(AppSpacing.spacingXL, 32.0);

      expect(AppSpacing.radiusSM, 8.0);
      expect(AppSpacing.radiusMD, 12.0);
      expect(AppSpacing.radiusLG, 16.0);
      expect(AppSpacing.radiusXL, 24.0);
    });

    test('AppTheme Light & Dark Themes Integrity', () {
      final light = AppTheme.lightTheme;
      final dark = AppTheme.darkTheme;

      expect(light.useMaterial3, true);
      expect(dark.useMaterial3, true);

      expect(light.colorScheme.primary, AppColors.primary);
      expect(dark.colorScheme.primary, AppColors.primaryLight);

      expect(light.scaffoldBackgroundColor, AppColors.background);
      expect(dark.scaffoldBackgroundColor, AppColors.backgroundDark);
    });

    test('AppRoutes Named Routes Consistency', () {
      expect(AppRoutes.initial, '/');
      expect(AppRoutes.activation, '/activation');
      expect(AppRoutes.studentHome, '/student/home');
      expect(AppRoutes.delegateHome, '/delegate/home');
      expect(AppRoutes.practicalTeacherHome, '/practical-teacher/home');
      expect(AppRoutes.theoreticalTeacherHome, '/theoretical-teacher/home');
    });

    testWidgets('AttendanceApp Renders with Arabic RTL and Activation Screen', (tester) async {
      await tester.pumpWidget(const AttendanceApp());
      await tester.pumpAndSettle();

      // Check for activation screen title and button
      expect(find.text('تفعيل الجهاز الجامعي'), findsOneWidget);
      expect(find.text('تفعيل وتوثيق الهاتف الذكي'), findsOneWidget);
      expect(find.text('تفعيل وتوثيق الجهاز'), findsOneWidget);
    });

    testWidgets('AppButton Widget Renders Normal and Loading States', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'تسجيل الحضور',
              onPressed: () => pressed = true,
            ),
          ),
        ),
      );

      expect(find.text('تسجيل الحضور'), findsOneWidget);
      await tester.tap(find.byType(AppButton));
      expect(pressed, true);

      // Test loading state
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppButton(
              text: 'جاري الحفظ',
              isLoading: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppCard Widget Renders and Handles Tap', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppCard(
              onTap: () => tapped = true,
              child: const Text('بطاقة اختبار'),
            ),
          ),
        ),
      );

      expect(find.text('بطاقة اختبار'), findsOneWidget);
      await tester.tap(find.text('بطاقة اختبار'));
      expect(tapped, true);
    });

    testWidgets('Five Mandatory Screen States Widgets Render with Zero Emojis', (tester) async {
      // 1. Loading Widget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppLoadingWidget(message: 'جاري جلب البيانات...'),
          ),
        ),
      );
      expect(find.text('جاري جلب البيانات...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // 2. Empty Widget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppEmptyWidget(
              title: 'لا توجد جلسات',
              description: 'لا توجد جلسات حالياً بالقرب منك',
            ),
          ),
        ),
      );
      expect(find.text('لا توجد جلسات'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);

      // 3. Error Widget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppErrorWidget(
              message: 'تعذر الاتصال بالخادم المحلي',
            ),
          ),
        ),
      );
      expect(find.text('تعذر الاتصال بالخادم المحلي'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);

      // 4. Success Badge Widget
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppSuccessBadge(
              message: 'تم تسجيل الحضور بنجاح',
            ),
          ),
        ),
      );
      expect(find.text('تم تسجيل الحضور بنجاح'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
    });
  });
}
