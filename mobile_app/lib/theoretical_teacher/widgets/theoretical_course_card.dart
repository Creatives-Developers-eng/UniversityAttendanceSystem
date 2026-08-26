import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../models/theoretical_course_model.dart';

/// Theoretical Course Overview Card with Deprivation Indicators
class TheoreticalCourseCard extends StatelessWidget {
  final TheoreticalCourseModel course;
  final VoidCallback? onViewReport;
  final VoidCallback? onViewDeprivationList;

  const TheoreticalCourseCard({
    super.key,
    required this.course,
    this.onViewReport,
    this.onViewDeprivationList,
  });

  @override
  Widget build(BuildContext context) {
    final hasAlerts = course.hasDeprivationAlerts;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Course Title & Code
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
                    const SizedBox(height: 2),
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
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: AppSpacing.roundedSM,
                          ),
                          child: Text(
                            'نظري • شعبة ${course.sectionNumber}',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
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
              if (course.deprivedCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacingSM,
                    vertical: AppSpacing.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: AppSpacing.roundedSM,
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    '${course.deprivedCount} محرومون',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Hall & Lecture Stats
          Wrap(
            spacing: AppSpacing.spacingMD,
            runSpacing: AppSpacing.spacingXS,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        course.hallName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.history_edu_rounded, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${course.totalLecturesGiven} محاضرة منجزة',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Attendance Percentage Bar
          ClipRRect(
            borderRadius: AppSpacing.roundedSM,
            child: LinearProgressIndicator(
              value: course.averageAttendanceRate / 100.0,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(
                hasAlerts ? AppColors.warning : AppColors.success,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Summary Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'متوسط الحضور: ${course.averageAttendanceRate.toStringAsFixed(1)}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.spacingSM),
              Flexible(
                child: Text(
                  'الطلاب: ${course.totalStudents} طالب',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Actions
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'تقرير الحضور والإحصائيات',
                  icon: Icons.bar_chart_rounded,
                  onPressed: onViewReport,
                ),
              ),
              const SizedBox(width: AppSpacing.spacingSM),
              if (course.warningCount > 0 || course.deprivedCount > 0)
                IconButton.outlined(
                  icon: const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                  tooltip: 'قائمة المحرومين والإنذارات',
                  onPressed: onViewDeprivationList,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
