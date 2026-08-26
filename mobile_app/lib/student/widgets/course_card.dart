import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../models/course_attendance_summary.dart';

/// Interactive Course Attendance Card with Progress and Deprivation Alerts
class CourseCard extends StatelessWidget {
  final CourseAttendanceSummary course;
  final VoidCallback? onTap;

  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = course.attendancePercentage;
    final isDeprived = course.isDeprived;
    final isWarning = course.isWarningActive;

    Color badgeColor;
    String badgeText;
    if (isDeprived) {
      badgeColor = AppColors.error;
      badgeText = 'إنذار حرمان (${course.absencePercentage.toStringAsFixed(0)}% غياب)';
    } else if (isWarning) {
      badgeColor = AppColors.warning;
      badgeText = 'تنبيه غياب (${course.absencePercentage.toStringAsFixed(0)}%)';
    } else {
      badgeColor = AppColors.success;
      badgeText = '${percentage.toStringAsFixed(0)}% حضور';
    }

    final isPractical = course.sectionType == 'PRACTICAL';

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Title, Type Badge, and Attendance Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.courseTitle,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacingXS),
                    Wrap(
                      spacing: AppSpacing.spacingSM,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.spacingSM,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: (isPractical ? AppColors.secondary : AppColors.primary).withValues(alpha: 0.1),
                            borderRadius: AppSpacing.roundedSM,
                          ),
                          child: Text(
                            isPractical ? 'عملي • شعبة ${course.sectionNumber}' : 'نظري • شعبة ${course.sectionNumber}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isPractical ? AppColors.secondary : AppColors.primary,
                            ),
                          ),
                        ),
                        Text(
                          course.courseCode,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacingSM,
                  vertical: AppSpacing.spacingXS,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: AppSpacing.roundedSM,
                  border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Progress Bar
          ClipRRect(
            borderRadius: AppSpacing.roundedSM,
            child: LinearProgressIndicator(
              value: percentage / 100.0,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(badgeColor),
            ),
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Bottom Stats Breakdown
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'المحاضر: ${course.teacherName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacingSM),
              Flexible(
                child: Text(
                  'حاضر: ${course.attendedLectures} / غائب: ${course.absentLectures}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
