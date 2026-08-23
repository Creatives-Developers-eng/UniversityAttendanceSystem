import 'package:flutter/material.dart';
import '../../../app/theme.dart';

/// Admin Dashboard Page Widget
/// Main overview screen presenting metrics, system status, and live session logs
class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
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
                color: AdminTheme.primary.withOpacity(0.35),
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
                        color: Colors.white.withOpacity(0.2),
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
                        color: Colors.white.withOpacity(0.85),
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
                  color: Colors.white.withOpacity(0.15),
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
              children: [
                _buildKpiCard(
                  title: 'إجمالي الطلاب المسجلين',
                  value: '1,248',
                  change: '+12% هذا الشهر',
                  isPositive: true,
                  icon: Icons.groups_rounded,
                  gradient: AdminTheme.primaryGradient,
                ),
                _buildKpiCard(
                  title: 'الأقسام الأكاديمية',
                  value: '8 أقسام',
                  change: 'محدث بانتظام',
                  isPositive: true,
                  icon: Icons.account_balance_rounded,
                  gradient: AdminTheme.cyanGradient,
                ),
                _buildKpiCard(
                  title: 'جلسات الحضور الحية',
                  value: '18 جلسة',
                  change: 'نشطة الآن بالقاعات',
                  isPositive: true,
                  icon: Icons.sensors_rounded,
                  gradient: AdminTheme.emeraldGradient,
                ),
                _buildKpiCard(
                  title: 'سجلات التدقيق والأمان',
                  value: '458 سجل',
                  change: 'لا يوجد انتهاكات',
                  isPositive: true,
                  icon: Icons.security_rounded,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String change,
    required bool isPositive,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(AdminTheme.spacingLG),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
        border: Border.all(color: AdminTheme.border),
        boxShadow: AdminTheme.softShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AdminTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      isPositive
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 16,
                      color: isPositive
                          ? AdminTheme.accentEmerald
                          : AdminTheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      change,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isPositive
                            ? AdminTheme.accentEmerald
                            : AdminTheme.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AdminTheme.spacingMD),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }
}
