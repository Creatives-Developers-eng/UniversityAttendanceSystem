import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import 'metric_card.dart';
import 'charts_widget.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero Gradient Welcome Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AdminTheme.spacingXL),
            decoration: BoxDecoration(
              gradient: AdminTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AdminTheme.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: AdminTheme.primary.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'النظام المركزي متصل ومؤمن بالكامل',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingMD),
                      const Text(
                        'مرحباً بك في لوحة الإدارة المركزية للجامعة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingSM),
                      Text(
                        'مراقبة فورية للطلاب والأقسام الأكاديمية والجلسات المزامنة دون أي تأخير.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: AdminTheme.spacingLG),
                      Wrap(
                        spacing: AdminTheme.spacingMD,
                        runSpacing: AdminTheme.spacingMD,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: const Text('إضافة قسم جديد'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AdminTheme.primary,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.download_rounded, size: 18),
                            label: const Text('تصدير التقرير العام'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white, width: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AdminTheme.spacingXL),
                Container(
                  padding: const EdgeInsets.all(AdminTheme.spacingLG),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.analytics_rounded,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AdminTheme.spacingXL),

          // KPI Metric Cards Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final int crossAxisCount = width > 1100 ? 4 : (width > 650 ? 2 : 1);

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: AdminTheme.spacingLG,
                crossAxisSpacing: AdminTheme.spacingLG,
                childAspectRatio: 1.8,
                children: const [
                  MetricCard(
                    title: 'إجمالي الطلاب المسجلين',
                    value: '1,248',
                    change: '+12% هذا الشهر',
                    isPositive: true,
                    icon: Icons.groups_rounded,
                    gradient: AdminTheme.primaryGradient,
                  ),
                  MetricCard(
                    title: 'الأقسام الأكاديمية',
                    value: '8 أقسام',
                    change: 'محدث بانتظام',
                    isPositive: true,
                    icon: Icons.account_balance_rounded,
                    gradient: AdminTheme.cyanGradient,
                  ),
                  MetricCard(
                    title: 'جلسات الحضور الحية',
                    value: '18 جلسة',
                    change: 'نشطة الآن بالقاعات',
                    isPositive: true,
                    icon: Icons.sensors_rounded,
                    gradient: AdminTheme.emeraldGradient,
                  ),
                  MetricCard(
                    title: 'سجلات التدقيق والأمان',
                    value: '458 سجل',
                    change: 'لا يوجد انتهاكات',
                    isPositive: true,
                    icon: Icons.security_rounded,
                    gradient: LinearGradient(
                      colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: AdminTheme.spacingXL),
          
          // Charts Section
          const DashboardChartsWidget(),
        ],
      ),
    );
  }
}
