import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../models/student_image_model.dart';

/// ImageQualityBadge: Displays quality score badge and compliance indicators
class ImageQualityBadge extends StatelessWidget {
  final StudentImageModel image;
  final bool showScore;

  const ImageQualityBadge({
    super.key,
    required this.image,
    this.showScore = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    IconData icon;

    switch (image.status) {
      case ImageStatus.enrolled:
        if (image.qualityScore >= 0.85) {
          bg = AdminTheme.successLight;
          fg = AdminTheme.success;
          label = 'جودة عالية';
          icon = Icons.verified_rounded;
        } else {
          bg = AdminTheme.primaryLight.withValues(alpha: 0.2);
          fg = AdminTheme.primary;
          label = 'مقبولة';
          icon = Icons.check_circle_outline_rounded;
        }
        break;
      case ImageStatus.rejected:
        bg = AdminTheme.errorLight;
        fg = AdminTheme.error;
        label = 'غير مطابقة';
        icon = Icons.highlight_off_rounded;
        break;
      case ImageStatus.pendingReview:
        bg = AdminTheme.warning.withValues(alpha: 0.15);
        fg = AdminTheme.warning;
        label = 'قيد المراجعة';
        icon = Icons.pending_outlined;
        break;
      case ImageStatus.missing:
        bg = AdminTheme.neutralLight;
        fg = AdminTheme.neutral;
        label = 'غير مسجلة';
        icon = Icons.image_not_supported_outlined;
        break;
    }

    return Tooltip(
      message: image.hasImage
          ? 'نسبة الجودة: ${image.qualityPercentage}%\nالوجه: ${image.hasFaceDetected ? "مكتشف" : "غير مكتشف"}\nالإضاءة: ${image.isLightingAdequate ? "جيدة" : "ضعيفة"}\nالتوسيط: ${image.isCentered ? "صحيح" : "غير متمركز"}'
          : 'لا توجد صورة مرجعية مسجلة للطالب',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: fg.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
            Text(
              showScore && image.hasImage ? '$label (${image.qualityPercentage}%)' : label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
