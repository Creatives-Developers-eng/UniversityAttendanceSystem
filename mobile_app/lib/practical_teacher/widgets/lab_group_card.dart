import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../models/lab_group_model.dart';

/// Practical Lab Group Overview Card
class LabGroupCard extends StatelessWidget {
  final LabGroupModel group;
  final VoidCallback? onStartExperiment;
  final VoidCallback? onViewDetails;

  const LabGroupCard({
    super.key,
    required this.group,
    this.onStartExperiment,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Course Title, Section Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.courseTitle,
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
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: AppSpacing.roundedSM,
                          ),
                          child: Text(
                            'مجموعة عملية • شعبة ${group.sectionNumber}',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                        Text(
                          group.courseCode,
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
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: AppSpacing.roundedSM,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Text(
                  '${group.completedExperiments}/${group.totalExperiments} تجارب',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Lab Room & Schedule Details
          Wrap(
            spacing: AppSpacing.spacingMD,
            runSpacing: AppSpacing.spacingXS,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.meeting_room_outlined, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        group.labRoomName,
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
                    const Icon(Icons.schedule_rounded, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${group.dayOfWeek} (${group.timeSlot})',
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

          // Progress Bar
          ClipRRect(
            borderRadius: AppSpacing.roundedSM,
            child: LinearProgressIndicator(
              value: group.progressPercentage / 100.0,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'بدء تحضير التجربة',
                  icon: Icons.science_outlined,
                  onPressed: onStartExperiment,
                ),
              ),
              const SizedBox(width: AppSpacing.spacingSM),
              IconButton.outlined(
                icon: const Icon(Icons.groups_outlined, color: AppColors.secondary),
                tooltip: 'استعراض طلاب المجموعة',
                onPressed: onViewDetails,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
