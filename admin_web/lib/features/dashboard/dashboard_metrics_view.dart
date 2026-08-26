import 'package:flutter/material.dart';
import '../../shared/tokens/app_colors.dart';
import '../../shared/tokens/app_spacing.dart';
import '../../shared/tokens/app_typography.dart';
import '../../shared/widgets/stat_kpi_card.dart';
import '../../shared/widgets/status_badge.dart';

/// Dashboard Metrics & Live Overview for Admin Web Dashboard
class DashboardMetricsView extends StatelessWidget {
  const DashboardMetricsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 KPI Summary Cards Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxisCount = width > 1100 ? 4 : width > 650 ? 2 : 1;
              return GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.spacingMD,
                mainAxisSpacing: AppSpacing.spacingMD,
                childAspectRatio: crossAxisCount == 1 ? 2.8 : 1.6,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  StatKpiCard(
                    title: 'إجمالي الطلاب المسجلين',
                    value: '3,450',
                    subtitle: 'في 8 أقسام أكاديمية',
                    icon: Icons.school_rounded,
                    color: AppColors.primary,
                    trend: '+12%',
                  ),
                  StatKpiCard(
                    title: 'جلسات اليوم النشطة',
                    value: '42',
                    subtitle: 'بث محلي بالـ QR',
                    icon: Icons.sensors_rounded,
                    color: AppColors.secondary,
                    trend: '+5%',
                  ),
                  StatKpiCard(
                    title: 'نسبة الحضور الإجمالية',
                    value: '94.2%',
                    subtitle: 'معدل الحضور التراكمي',
                    icon: Icons.fact_check_rounded,
                    color: AppColors.success,
                    trend: '+2.1%',
                  ),
                  StatKpiCard(
                    title: 'الأجهزة المرخصة',
                    value: '128',
                    subtitle: 'رموز تفعيل نشطة',
                    icon: Icons.vpn_key_rounded,
                    color: AppColors.warning,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: AppSpacing.spacingLG),

          // Two Column Section: Live Sessions & Recent Activity (Responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              final activeSessionsWidget = _buildActiveSessionsCard();
              final recentActivityWidget = _buildRecentActivityCard();

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: activeSessionsWidget),
                    const SizedBox(width: AppSpacing.spacingMD),
                    Expanded(flex: 2, child: recentActivityWidget),
                  ],
                );
              } else {
                return Column(
                  children: [
                    activeSessionsWidget,
                    const SizedBox(height: AppSpacing.spacingMD),
                    recentActivityWidget,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSessionsCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacingLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.live_tv_rounded, size: 20, color: AppColors.primary),
                    SizedBox(width: AppSpacing.spacingSM),
                    Expanded(
                      child: Text(
                        'الجلسات المنعقدة حالياً في القاعات',
                        style: AppTypography.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.spacingSM),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '4 جلسات نشطة',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacingMD),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.spacingMD),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 40,
              dataRowMaxHeight: 48,
              headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
              columns: const [
                DataColumn(label: Text('المقرر الدراسي', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                DataColumn(label: Text('الشعبة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                DataColumn(label: Text('القاعة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                DataColumn(label: Text('الأستاذ / المندوب', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                DataColumn(label: Text('نسبة الحضور', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
                DataColumn(label: Text('الحالة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700))),
              ],
              rows: const [
                DataRow(cells: [
                  DataCell(Text('هندسة البرمجيات المتقدمة', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                  DataCell(Text('شعبة 01 (نظري)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('مدرج ابن الهيثم (A1)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('أ.د. عبد الرحمن الحمادي', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('38 / 45 (84%)', style: TextStyle(fontFamily: 'Cairo', color: AppColors.success, fontWeight: FontWeight.w700))),
                  DataCell(StatusBadge(label: 'جلسة مفتوحة', type: StatusBadgeType.success)),
                ]),
                DataRow(cells: [
                  DataCell(Text('مختبر أمن النظم والشبكات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                  DataCell(Text('شعبة 02 (عملي)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('معمل الحاسوب (Lab 4)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('محمد طه العديني (مندوب)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('28 / 30 (93%)', style: TextStyle(fontFamily: 'Cairo', color: AppColors.success, fontWeight: FontWeight.w700))),
                  DataCell(StatusBadge(label: 'جلسة مفتوحة', type: StatusBadgeType.success)),
                ]),
                DataRow(cells: [
                  DataCell(Text('خوارزميات وهياكل البيانات', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w600))),
                  DataCell(Text('شعبة 01 (نظري)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('قاعة الخوارزمي (B2)', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('د. هاني اليافعي', style: TextStyle(fontFamily: 'Cairo'))),
                  DataCell(Text('52 / 60 (86%)', style: TextStyle(fontFamily: 'Cairo', color: AppColors.success, fontWeight: FontWeight.w700))),
                  DataCell(StatusBadge(label: 'جلسة مقفلة', type: StatusBadgeType.warning)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacingLG),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMD),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 20, color: AppColors.secondary),
              SizedBox(width: AppSpacing.spacingSM),
              Expanded(
                child: Text(
                  'سجل النشاط اللحظي للنظام',
                  style: AppTypography.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacingMD),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.spacingMD),
          _buildActivityTile(
            icon: Icons.check_circle_outline_rounded,
            title: 'تسجيل حضور عبر البصمة الحيوية',
            subtitle: 'الطالب: أحمد العولقي (هندسة البرمجيات)',
            time: 'منذ دقيقة',
            color: AppColors.success,
          ),
          _buildActivityTile(
            icon: Icons.vpn_key_rounded,
            title: 'توثيق هاتف جديد للمندوب',
            subtitle: 'المندوب: صالح العولقي (Galaxy A54)',
            time: 'منذ 8 دقائق',
            color: AppColors.primary,
          ),
          _buildActivityTile(
            icon: Icons.sensors_rounded,
            title: 'بدء خادم مصغر وبث QR محلي',
            subtitle: 'مختبر أمن النظم والشبكات - شعبة 02',
            time: 'منذ 15 دقيقة',
            color: AppColors.secondary,
          ),
          _buildActivityTile(
            icon: Icons.assignment_turned_in_rounded,
            title: 'اعتماد تحضير يدوي استثنائي',
            subtitle: 'بواسطة: أ.د. عبد الرحمن الحمادي',
            time: 'منذ 25 دقيقة',
            color: AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacingMD),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.spacingSM),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: AppSpacing.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(subtitle, style: AppTypography.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
