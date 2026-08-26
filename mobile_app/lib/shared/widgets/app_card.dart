import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Standard Design System Card Container
/// Implements elevation, radiusMD, border token, and responsive padding
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? elevation;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBg = isDark ? AppColors.surfaceDark : AppColors.surface;
    final defaultBorder = isDark ? AppColors.borderDark : AppColors.border;

    final cardWidget = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.spacingMD),
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBg,
        borderRadius: AppSpacing.roundedMD,
        border: Border.all(color: borderColor ?? defaultBorder, width: 1),
        boxShadow: elevation != null && elevation! > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: child,
    );

    final wrappedMargin = margin ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacingMD,
          vertical: AppSpacing.spacingSM,
        );

    if (onTap != null) {
      return Padding(
        padding: wrappedMargin,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppSpacing.roundedMD,
          child: cardWidget,
        ),
      );
    }

    return Padding(
      padding: wrappedMargin,
      child: cardWidget,
    );
  }
}
