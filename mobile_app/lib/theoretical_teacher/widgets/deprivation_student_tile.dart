import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../models/deprivation_student_report.dart';

/// Deprivation Report Student Row Tile
class DeprivationStudentTile extends StatelessWidget {
  final DeprivationStudentReport student;

  const DeprivationStudentTile({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    switch (student.level) {
      case DeprivationLevel.deprived:
        badgeColor = AppColors.error;
        badgeText = 'محروم رسمياً';
        badgeIcon = Icons.cancel_outlined;
        break;
      case DeprivationLevel.warning:
        badgeColor = AppColors.warning;
        badgeText = 'تنبيه حرمان';
        badgeIcon = Icons.warning_amber_rounded;
        break;
      case DeprivationLevel.safe:
        badgeColor = AppColors.success;
        badgeText = 'حضور منتظم';
        badgeIcon = Icons.check_circle_outline_rounded;
        break;
    }

    return AppCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingXS,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: badgeColor.withValues(alpha: 0.12),
            child: Icon(badgeIcon, color: badgeColor, size: 20),
          ),
          const SizedBox(width: AppSpacing.spacingMD),

          // Student Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.studentName,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'الرقم: ${student.studentNumber} • غياب: ${student.absentCount} من ${student.totalLectures} محاضرات',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Percentage & Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacingSM,
              vertical: AppSpacing.spacingXS,
            ),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedSM,
              border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  badgeText,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
                Text(
                  '${student.absencePercentage.toStringAsFixed(0)}% غياب',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: badgeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
