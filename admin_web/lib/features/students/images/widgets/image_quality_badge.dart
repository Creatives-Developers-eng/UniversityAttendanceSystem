import 'package:flutter/material.dart';
import 'package:admin_web/app/theme.dart';

enum ImageQuality { excellent, acceptable, poor, missing }

class ImageQualityBadge extends StatelessWidget {
  final ImageQuality quality;

  const ImageQualityBadge({super.key, required this.quality});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    switch (quality) {
      case ImageQuality.excellent:
        badgeColor = AdminTheme.success;
        badgeText = 'ممتازة';
        badgeIcon = Icons.check_circle_rounded;
        break;
      case ImageQuality.acceptable:
        badgeColor = AdminTheme.warning;
        badgeText = 'مقبولة';
        badgeIcon = Icons.info_rounded;
        break;
      case ImageQuality.poor:
        badgeColor = AdminTheme.error;
        badgeText = 'ضعيفة';
        badgeIcon = Icons.error_rounded;
        break;
      case ImageQuality.missing:
        badgeColor = AdminTheme.textSecondary;
        badgeText = 'غير متوفرة';
        badgeIcon = Icons.help_outline_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AdminTheme.spacingSM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(badgeIcon, size: 14, color: badgeColor),
          const SizedBox(width: 4),
          Text(
            badgeText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}
