import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/lab_group_model.dart';
import '../services/practical_teacher_service.dart';
import '../widgets/lab_group_card.dart';

/// Practical Teacher Dashboard View
class PracticalDashboardView extends StatefulWidget {
  final ValueChanged<LabGroupModel>? onStartExperiment;
  final ValueChanged<LabGroupModel>? onViewDetails;

  const PracticalDashboardView({
    super.key,
    this.onStartExperiment,
    this.onViewDetails,
  });

  @override
  State<PracticalDashboardView> createState() => _PracticalDashboardViewState();
}

class _PracticalDashboardViewState extends State<PracticalDashboardView> {
  final _service = PracticalTeacherService();
  bool _isLoading = true;
  List<LabGroupModel> _todaySessions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final sessions = await _service.getTodayLabSessions();
    if (mounted) {
      setState(() {
        _todaySessions = sessions;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل لوحة تحكم المعامل...');
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingMD),
      children: [
        // Teacher Info Banner
        const AppCard(
          backgroundColor: AppColors.secondary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                 Icon(Icons.science_rounded, color: Colors.white, size: 24),
                   SizedBox(width: AppSpacing.spacingSM),
                   Expanded(
                    child: Text(
                      'بوابة أستاذ المختبرات العملية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.spacingMD),
              Text(
                'يمكنك إدارة مجموعات المعامل، رصد حضور التجارب العملية وتقييم أداء الطلاب واعتماد الأعذار المرضية.',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Section Title
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
          child: Text(
            'جلسات المعامل المجدولة لليوم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacingSM),

        if (_todaySessions.isEmpty)
          const AppEmptyWidget(
            title: 'لا توجد جلسات معامل اليوم',
            description: 'لا توجد مجموعات معملية مجدولة في جدول اليوم',
          )
        else
          ..._todaySessions.map(
            (group) => LabGroupCard(
              group: group,
              onStartExperiment: () => widget.onStartExperiment?.call(group),
              onViewDetails: () => widget.onViewDetails?.call(group),
            ),
          ),
      ],
    );
  }
}
