import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../models/lab_attendance_record.dart';

/// Student Practical Record Row Tile in Lab Session
class LabAttendanceRowTile extends StatelessWidget {
  final LabAttendanceRecord student;
  final ValueChanged<String>? onStatusChanged;
  final ValueChanged<double?>? onScoreChanged;

  const LabAttendanceRowTile({
    super.key,
    required this.student,
    this.onStatusChanged,
    this.onScoreChanged,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusTitle;
    IconData statusIcon;

    switch (student.attendanceState.toLowerCase()) {
      case 'present':
        statusColor = AppColors.success;
        statusTitle = 'حاضر';
        statusIcon = Icons.check_circle_outline_rounded;
        break;
      case 'excused':
        statusColor = AppColors.secondary;
        statusTitle = 'معذور';
        statusIcon = Icons.verified_user_outlined;
        break;
      default:
        statusColor = AppColors.error;
        statusTitle = 'غائب';
        statusIcon = Icons.cancel_outlined;
    }

    return AppCard(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingXS,
      ),
      child: Row(
        children: [
          // Status Icon
          CircleAvatar(
            backgroundColor: statusColor.withValues(alpha: 0.12),
            child: Icon(statusIcon, color: statusColor, size: 20),
          ),
          const SizedBox(width: AppSpacing.spacingMD),

          // Student Info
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
                  'الرقم: ${student.studentNumber}${student.experimentScore != null ? ' • الدرجة: ${student.experimentScore}/10' : ''}',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Status Selector Popup
          PopupMenuButton<String>(
            initialValue: student.attendanceState,
            onSelected: onStatusChanged,
            shape: const RoundedRectangleBorder(borderRadius: AppSpacing.roundedMD),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacingSM,
                vertical: AppSpacing.spacingXS,
              ),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: AppSpacing.roundedSM,
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    statusTitle,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_drop_down_rounded, color: statusColor, size: 18),
                ],
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'Present',
                child: Text('حاضر', style: TextStyle(fontFamily: 'Cairo', color: AppColors.success)),
              ),
              PopupMenuItem(
                value: 'Absent',
                child: Text('غائب', style: TextStyle(fontFamily: 'Cairo', color: AppColors.error)),
              ),
              PopupMenuItem(
                value: 'Excused',
                child: Text('عذر معتمد', style: TextStyle(fontFamily: 'Cairo', color: AppColors.secondary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
