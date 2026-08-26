import 'package:flutter/material.dart';
import '../../app/theme.dart';
import 'models/dashboard_metrics_model.dart';
import 'metric_card.dart';
import 'charts_widget.dart';

/// DashboardView: Overview Metrics & Live Activity Control for University Administration
class DashboardView extends StatefulWidget {
  final DashboardMetricsModel? initialMetrics;

  const DashboardView({
    super.key,
    this.initialMetrics,
  });

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late DashboardMetricsModel _metrics;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _metrics = widget.initialMetrics ?? DashboardMetricsModel.fromJson(const {});
  }

  Future<void> _refreshMetrics() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 400));
    if (mounted) {
      setState(() {
        _metrics = DashboardMetricsModel.fromJson(const {});
        _isLoading = false;
        _errorMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AdminTheme.primary),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AdminTheme.error),
            const SizedBox(height: AdminTheme.spacingMD),
            Text(
              _errorMessage!,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 14,
                color: AdminTheme.textSecondary,
              ),
            ),
            const SizedBox(height: AdminTheme.spacingSM),
            ElevatedButton.icon(
              onPressed: _refreshMetrics,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;
        final crossAxisCount = isDesktop ? 4 : 2;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AdminTheme.spacingLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Page Header & Quick Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لوحة المؤشرات والعمليات المركزية',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'متابعة الحضور المباشر وحالة الجلسات الأكاديمية بالكلية',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: _refreshMetrics,
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: const Text(
                      'تحديث البيانات',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminTheme.primary,
                      side: const BorderSide(color: AdminTheme.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AdminTheme.spacingMD,
                        vertical: AdminTheme.spacingSM,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingLG),

              // KPI Metric Cards Grid
              GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AdminTheme.spacingMD,
                mainAxisSpacing: AdminTheme.spacingMD,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: isDesktop ? 1.7 : 1.4,
                children: [
                  MetricCard(
                    title: 'إجمالي الطلاب المسجلين',
                    value: '${_metrics.totalStudents}',
                    icon: Icons.people_alt_rounded,
                    accentColor: AdminTheme.primary,
                    trendText: '+5.2%',
                    subtitle: 'مقارنة بالفصل السابق',
                  ),
                  MetricCard(
                    title: 'نسبة الحضور الإجمالية',
                    value: '${_metrics.overallAttendancePercentage}%',
                    icon: Icons.fact_check_rounded,
                    accentColor: AdminTheme.success,
                    trendText: '+1.8%',
                    subtitle: 'أعلى من المعدل العام',
                  ),
                  MetricCard(
                    title: 'الجلسات الأكاديمية النشطة',
                    value: '${_metrics.activeSessionsCount}',
                    icon: Icons.sensors_rounded,
                    accentColor: AdminTheme.secondary,
                    subtitle: 'جلسة تبث حالياً في القاعات',
                  ),
                  MetricCard(
                    title: 'طلبات الاعتماد اليدوي',
                    value: '${_metrics.pendingManualApprovals}',
                    icon: Icons.verified_user_rounded,
                    accentColor: AdminTheme.warning,
                    subtitle: 'طلب بانتظار مراجعة العمادة',
                    isPositiveTrend: false,
                  ),
                ],
              ),
              const SizedBox(height: AdminTheme.spacingLG),

              // Chart & Department Summary Row
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: AttendanceTrendChart(trends: _metrics.weeklyTrends),
                    ),
                    const SizedBox(width: AdminTheme.spacingMD),
                    Expanded(
                      flex: 2,
                      child: _buildDepartmentSummaryCard(),
                    ),
                  ],
                )
              else ...[
                AttendanceTrendChart(trends: _metrics.weeklyTrends),
                const SizedBox(height: AdminTheme.spacingMD),
                _buildDepartmentSummaryCard(),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildDepartmentSummaryCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        side: const BorderSide(color: AdminTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'حضور الأقسام العلمية',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: AdminTheme.spacingSM),
            ..._metrics.departmentSummaries.map((dept) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AdminTheme.spacingXS),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dept.departmentName,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AdminTheme.textPrimary,
                          ),
                        ),
                        Text(
                          '${dept.attendanceRate}%',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AdminTheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: dept.attendanceRate / 100.0,
                      backgroundColor: AdminTheme.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(AdminTheme.primary),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
