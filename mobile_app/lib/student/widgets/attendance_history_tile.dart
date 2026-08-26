import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../models/attendance_history_item.dart';

/// Attendance History Record Item Tile
class AttendanceHistoryTile extends StatelessWidget {
  final AttendanceHistoryItem item;

  const AttendanceHistoryTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusTitle;
    IconData statusIcon;

    switch (item.attendanceState.toLowerCase()) {
      case 'present':
        statusColor = AppColors.success;
        statusTitle = 'حاضر';
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case 'absent':
        statusColor = AppColors.error;
        statusTitle = 'غائب';
        statusIcon = Icons.cancel_outlined;
        break;
      case 'late':
        statusColor = AppColors.warning;
        statusTitle = 'متأخر';
        statusIcon = Icons.access_time_rounded;
        break;
      case 'excused':
        statusColor = AppColors.secondary;
        statusTitle = 'عذر مقبول';
        statusIcon = Icons.verified_user_outlined;
        break;
      default:
        statusColor = AppColors.textSecondary;
        statusTitle = item.attendanceState;
        statusIcon = Icons.help_outline_rounded;
    }

    final formattedDate =
        '${item.lectureDate.year}-${item.lectureDate.month.toString().padLeft(2, '0')}-${item.lectureDate.day.toString().padLeft(2, '0')}';

    return AppCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingXS,
      ),
      child: Row(
        children: [
          // Status Icon Container
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacingSM),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.spacingMD),

          // Course and Date Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.courseTitle,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$formattedDate • طريقة التحضير: ${item.attendanceMethod}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.note != null && item.note!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.note!,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: statusColor,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacingSM,
              vertical: AppSpacing.spacingXS,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: AppSpacing.roundedSM,
            ),
            child: Text(
              statusTitle,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
