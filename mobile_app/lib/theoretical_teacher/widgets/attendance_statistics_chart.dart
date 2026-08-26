import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';

/// Visual Attendance Statistics Distribution Widget
class AttendanceStatisticsChart extends StatelessWidget {
  final int totalStudents;
  final int safeCount;
  final int warningCount;
  final int deprivedCount;

  const AttendanceStatisticsChart({
    super.key,
    required this.totalStudents,
    required this.safeCount,
    required this.warningCount,
    required this.deprivedCount,
  });

  @override
  Widget build(BuildContext context) {
    final safeRatio = totalStudents > 0 ? safeCount / totalStudents : 0.0;
    final warningRatio = totalStudents > 0 ? warningCount / totalStudents : 0.0;
    final deprivedRatio = totalStudents > 0 ? deprivedCount / totalStudents : 0.0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مؤشر توزيع الحرمان الأكاديمي',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacingMD),

          // Segmented Progress Bar
          ClipRRect(
            borderRadius: AppSpacing.roundedSM,
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  if (safeRatio > 0)
                    Expanded(
                      flex: (safeRatio * 100).toInt(),
                      child: Container(color: AppColors.success),
                    ),
                  if (warningRatio > 0)
                    Expanded(
                      flex: (warningRatio * 100).toInt(),
                      child: Container(color: AppColors.warning),
                    ),
                  if (deprivedRatio > 0)
                    Expanded(
                      flex: (deprivedRatio * 100).toInt(),
                      child: Container(color: AppColors.error),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.spacingLG),

          // Metric Badges
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem('منتظمون', safeCount, AppColors.success),
              Container(height: 30, width: 1, color: AppColors.border),
              _buildLegendItem('إنذار', warningCount, AppColors.warning),
              Container(height: 30, width: 1, color: AppColors.border),
              _buildLegendItem('محرومون', deprivedCount, AppColors.error),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, int count, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        Text(
          '$count طالب',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
