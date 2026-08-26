import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/theoretical_course_model.dart';
import '../services/theoretical_teacher_service.dart';
import '../widgets/attendance_statistics_chart.dart';

/// Statistical Reports & Course Analysis View
class TheoryReportsView extends StatefulWidget {
  final TheoreticalCourseModel? course;

  const TheoryReportsView({super.key, this.course});

  @override
  State<TheoryReportsView> createState() => _TheoryReportsViewState();
}

class _TheoryReportsViewState extends State<TheoryReportsView> {
  final _service = TheoreticalTeacherService();
  bool _isLoading = true;
  TheoreticalCourseModel? _currentCourse;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    if (widget.course != null) {
      _currentCourse = widget.course;
      _isLoading = false;
    } else {
      final list = await _service.getAssignedCourses();
      _currentCourse = list.isNotEmpty ? list.first : null;
      _isLoading = false;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري إعداد تقرير الحضور والإحصائيات...');
    }

    if (_currentCourse == null) {
      return const AppEmptyWidget(
        title: 'لا توجد بيانات تقارير',
        description: 'اختر مقرراً من القائمة لاستعراض تقريره',
      );
    }

    final c = _currentCourse!;
    final safeCount = c.totalStudents - c.warningCount - c.deprivedCount;

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.spacingMD,
        vertical: AppSpacing.spacingMD,
      ),
      children: [
        // Course Info Card
        AppCard(
          backgroundColor: AppColors.primary,
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              Text(
                c.courseTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${c.courseCode} • ${c.departmentName} • شعبة ${c.sectionNumber}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Visual Distribution Chart
        AttendanceStatisticsChart(
          totalStudents: c.totalStudents,
          safeCount: safeCount,
          warningCount: c.warningCount,
          deprivedCount: c.deprivedCount,
        ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Detailed Metrics Card
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'المؤشرات الأكاديمية للمقرر',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.spacingMD),
              _buildMetricRow('إجمالي المحاضرات المنفذة:', '${c.totalLecturesGiven} محاضرة'),
              const Divider(color: AppColors.border),
              _buildMetricRow('متوسط نسبة الحضور العام:', '${c.averageAttendanceRate}%'),
              const Divider(color: AppColors.border),
              _buildMetricRow('الطلاب المعرضون للحرمان (15%-20%):', '${c.warningCount} طالب', color: AppColors.warning),
              const Divider(color: AppColors.border),
              _buildMetricRow('الطلاب المحرومون رسمياً (>=20%):', '${c.deprivedCount} طالب', color: AppColors.error),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingLG),

        // Action: Export PDF Report
        AppButton(
          text: 'تصدير التقرير الرسمي (PDF)',
          icon: Icons.picture_as_pdf_rounded,
          type: AppButtonType.primary,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'تم تصدير تقرير الحرمان الأكاديمي بصيغة PDF بنجاح',
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
                backgroundColor: AppColors.success,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMetricRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
