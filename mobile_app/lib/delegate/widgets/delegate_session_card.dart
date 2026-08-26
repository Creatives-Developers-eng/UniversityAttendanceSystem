import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../models/delegate_session_model.dart';

/// Delegate Session Overview Card
class DelegateSessionCard extends StatelessWidget {
  final DelegateSessionModel session;
  final VoidCallback? onStartSession;
  final VoidCallback? onViewRoster;

  const DelegateSessionCard({
    super.key,
    required this.session,
    this.onStartSession,
    this.onViewRoster,
  });

  @override
  Widget build(BuildContext context) {
    Color stateColor;
    String stateTitle;
    IconData stateIcon;

    switch (session.sessionState) {
      case AcademicSessionState.open:
        stateColor = AppColors.success;
        stateTitle = 'جلسة جارية (مفتوحة)';
        stateIcon = Icons.sensors_rounded;
        break;
      case AcademicSessionState.locked:
        stateColor = AppColors.warning;
        stateTitle = 'مغلقة مؤقتاً';
        stateIcon = Icons.lock_outline_rounded;
        break;
      case AcademicSessionState.closed:
        stateColor = AppColors.textSecondary;
        stateTitle = 'مكتملة ومغلقة';
        stateIcon = Icons.check_circle_outline_rounded;
        break;
      case AcademicSessionState.created:
        stateColor = AppColors.primary;
        stateTitle = 'جاهزة للبدء';
        stateIcon = Icons.play_circle_outline_rounded;
        break;
    }

    final isPractical = session.sectionType == 'PRACTICAL';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Course Title & Session State Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.courseTitle,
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
                            color: (isPractical ? AppColors.secondary : AppColors.primary).withValues(alpha: 0.1),
                            borderRadius: AppSpacing.roundedSM,
                          ),
                          child: Text(
                            isPractical ? 'عملي • شعبة ${session.sectionNumber}' : 'نظري • شعبة ${session.sectionNumber}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isPractical ? AppColors.secondary : AppColors.primary,
                            ),
                          ),
                        ),
                        Text(
                          session.courseCode,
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
                  color: stateColor.withValues(alpha: 0.12),
                  borderRadius: AppSpacing.roundedSM,
                  border: Border.all(color: stateColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(stateIcon, color: stateColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      stateTitle,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: stateColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Hall & Instructor Details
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
                        session.hallName,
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
                    const Icon(Icons.person_outline_rounded, size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        session.teacherName,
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

          // Attendance Counter Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacingMD,
              vertical: AppSpacing.spacingSM,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppSpacing.roundedSM,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'نسبة الحضور: ${session.attendanceRate.toStringAsFixed(0)}%',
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
                    'الحاضرون: ${session.presentCount} من ${session.totalStudents}',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.spacingMD),

          // Action Buttons
          Row(
            children: [
              if (session.isOpen)
                Expanded(
                  child: AppButton(
                    text: 'متابعة البث الحي',
                    icon: Icons.sensors_rounded,
                    onPressed: onStartSession,
                  ),
                )
              else if (session.sessionState == AcademicSessionState.created)
                Expanded(
                  child: AppButton(
                    text: 'بدء الجلسة الآن',
                    icon: Icons.play_arrow_rounded,
                    onPressed: onStartSession,
                  ),
                )
              else
                Expanded(
                  child: AppButton(
                    text: 'استعراض الكشف',
                    icon: Icons.receipt_long_rounded,
                    type: AppButtonType.outlined,
                    onPressed: onViewRoster,
                  ),
                ),
              const SizedBox(width: AppSpacing.spacingSM),
              if (session.isOpen || session.isLocked)
                IconButton.outlined(
                  icon: const Icon(Icons.list_alt_rounded, color: AppColors.primary),
                  onPressed: onViewRoster,
                  tooltip: 'كشف الحضور',
                ),
            ],
          ),
        ],
      ),
    );
  }
}
