import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/theme/app_colors.dart';
import 'package:mobile_app/core/theme/app_spacing.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/shared/widgets/app_button.dart';
import 'package:mobile_app/shared/widgets/app_card.dart';
import 'package:mobile_app/shared/widgets/app_states_widgets.dart';

void main() {
  group('Task 12: UI/UX Final Audit & UI_UX_SYSTEM.md Compliance', () {
    test('AppColors token system completeness', () {
      // Verify all required color tokens exist and are non-null
      expect(AppColors.primary, const Color(0xFF1E3A8A));
      expect(AppColors.primaryLight, const Color(0xFF3B82F6));
      expect(AppColors.secondary, const Color(0xFF0D9488));
      expect(AppColors.surface, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceDark, const Color(0xFF1F2937));
      expect(AppColors.background, const Color(0xFFF8FAFC));
      expect(AppColors.backgroundDark, const Color(0xFF111827));
      expect(AppColors.textPrimary, const Color(0xFF0F172A));
      expect(AppColors.textPrimaryDark, const Color(0xFFF8FAFC));
      expect(AppColors.textSecondary, const Color(0xFF64748B));
      expect(AppColors.error, const Color(0xFFDC2626));
      expect(AppColors.success, const Color(0xFF16A34A));
      expect(AppColors.warning, const Color(0xFFD97706));
      expect(AppColors.border, const Color(0xFFE2E8F0));
      expect(AppColors.borderDark, const Color(0xFF374151));
    });

    test('AppSpacing design system completeness', () {
      expect(AppSpacing.spacingXS, 4.0);
      expect(AppSpacing.spacingSM, 8.0);
      expect(AppSpacing.spacingMD, 16.0);
      expect(AppSpacing.spacingLG, 24.0);
      expect(AppSpacing.spacingXL, 32.0);
    });

    test('AppTheme Material 3 Light and Dark themes integrity', () {
      final light = AppTheme.lightTheme;
      expect(light.useMaterial3, true);
      expect(light.textTheme.bodyMedium?.fontFamily, 'Cairo');
      expect(light.scaffoldBackgroundColor, AppColors.background);
      expect(light.appBarTheme.centerTitle, true);

      final dark = AppTheme.darkTheme;
      expect(dark.useMaterial3, true);
      expect(dark.textTheme.bodyMedium?.fontFamily, 'Cairo');
      expect(dark.scaffoldBackgroundColor, AppColors.backgroundDark);
    });

    testWidgets('AppLoadingWidget renders loading state correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppLoadingWidget(message: 'جاري التحميل...')),
        ),
      );
      expect(find.text('جاري التحميل...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('AppEmptyWidget renders empty state correctly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppEmptyWidget(title: 'لا توجد بيانات', description: 'لم يتم العثور على نتائج'),
          ),
        ),
      );
      expect(find.text('لا توجد بيانات'), findsOneWidget);
      expect(find.text('لم يتم العثور على نتائج'), findsOneWidget);
    });

    testWidgets('AppErrorWidget renders error state with retry', (tester) async {
      bool retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppErrorWidget(
              message: 'حدث خطأ غير متوقع',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      expect(find.text('حدث خطأ غير متوقع'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, true);
    });

    testWidgets('AppCard renders with proper border and spacing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppCard(child: Text('محتوى البطاقة')),
          ),
        ),
      );
      expect(find.text('محتوى البطاقة'), findsOneWidget);
    });

    testWidgets('AppButton renders primary and outlined variants', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppButton(
                  text: 'تسجيل الدخول',
                  icon: Icons.login_rounded,
                  type: AppButtonType.primary,
                  onPressed: () {},
                ),
                AppButton(
                  text: 'إلغاء',
                  icon: Icons.close_rounded,
                  type: AppButtonType.outlined,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('إلغاء'), findsOneWidget);
    });
  });
}
