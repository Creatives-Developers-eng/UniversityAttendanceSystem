import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/theoretical_course_model.dart';
import '../services/theoretical_teacher_service.dart';
import '../widgets/theoretical_course_card.dart';

/// Theoretical Teacher Dashboard Screen
class TheoreticalDashboardView extends StatefulWidget {
  final ValueChanged<TheoreticalCourseModel>? onViewReport;
  final ValueChanged<TheoreticalCourseModel>? onViewDeprivationList;

  const TheoreticalDashboardView({
    super.key,
    this.onViewReport,
    this.onViewDeprivationList,
  });

  @override
  State<TheoreticalDashboardView> createState() => _TheoreticalDashboardViewState();
}

class _TheoreticalDashboardViewState extends State<TheoreticalDashboardView> {
  final _service = TheoreticalTeacherService();
  bool _isLoading = true;
  List<TheoreticalCourseModel> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    final list = await _service.getAssignedCourses();
    if (mounted) {
      setState(() {
        _courses = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل لوحة التحكم وإحصائيات المقررات...');
    }

    final totalStudents = _courses.fold(0, (sum, c) => sum + c.totalStudents);
    final totalDeprived = _courses.fold(0, (sum, c) => sum + c.deprivedCount);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingMD),
      children: [
        // Teacher Profile Banner Card
        AppCard(
          backgroundColor: AppColors.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.school_rounded, color: Colors.white, size: 24),
                  SizedBox(width: AppSpacing.spacingSM),
                  Expanded(
                    child: Text(
                      'بوابة أستاذ المقرر النظري',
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
              const SizedBox(height: AppSpacing.spacingMD),
              const Text(
                'متابعة شاملة لنسب الحضور والغياب، كشف إنذارات الحرمان التلقائي، واستعراض تقارير الشعب.',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: AppSpacing.spacingLG),

              // KPI Stats
              Container(
                padding: const EdgeInsets.all(AppSpacing.spacingMD),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedMD,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text('إجمالي المقررات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70)),
                          Text('${_courses.length}', style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                    Container(height: 36, width: 1, color: Colors.white24),
                    Expanded(
                      child: Column(
                        children: [
                          const Text('إجمالي الطلاب', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70)),
                          Text('$totalStudents', style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                    Container(height: 36, width: 1, color: Colors.white24),
                    Expanded(
                      child: Column(
                        children: [
                          const Text('إنذارات الحرمان', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white70)),
                          Text('$totalDeprived', style: const TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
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
            'المقررات والشعب المسندة',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacingSM),

        if (_courses.isEmpty)
          const AppEmptyWidget(
            title: 'لا توجد مقررات مسندة',
            description: 'لم يتم إسناد أي مقررات نظرية لحسابك بعد',
          )
        else
          ..._courses.map(
            (course) => TheoreticalCourseCard(
              course: course,
              onViewReport: () => widget.onViewReport?.call(course),
              onViewDeprivationList: () => widget.onViewDeprivationList?.call(course),
            ),
          ),
      ],
    );
  }
}
