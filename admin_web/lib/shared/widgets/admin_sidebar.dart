import 'package:flutter/material.dart';
import '../../features/settings/models/system_settings_model.dart';
import '../../features/settings/services/system_settings_service.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

class SidebarItem {
  final int index;
  final String title;
  final IconData icon;

  const SidebarItem({
    required this.index,
    required this.title,
    required this.icon,
  });
}

/// Navigation Sidebar for Admin Web Dashboard
class AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const AdminSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  static const List<SidebarItem> mainItems = [
    SidebarItem(index: 0, title: 'لوحة المؤشرات', icon: Icons.dashboard_rounded),
    SidebarItem(index: 1, title: 'الأقسام الأكاديمية', icon: Icons.business_rounded),
    SidebarItem(index: 2, title: 'السنوات الدراسية', icon: Icons.calendar_today_rounded),
    SidebarItem(index: 3, title: 'الفصول الدراسية', icon: Icons.date_range_rounded),
    SidebarItem(index: 4, title: 'المقررات الدراسية', icon: Icons.menu_book_rounded),
    SidebarItem(index: 5, title: 'الشعب الدراسية', icon: Icons.groups_rounded),
    SidebarItem(index: 6, title: 'إدارة الطلاب', icon: Icons.school_rounded),
    SidebarItem(index: 7, title: 'الكادر التدريسي', icon: Icons.co_present_rounded),
    SidebarItem(index: 8, title: 'مناديب الشعب', icon: Icons.badge_rounded),
    SidebarItem(index: 9, title: 'رموز تفعيل الأجهزة', icon: Icons.vpn_key_rounded),
    SidebarItem(index: 10, title: 'تسجيل وتوزيع الطلاب', icon: Icons.how_to_reg_rounded),
    SidebarItem(index: 11, title: 'تكليفات الأساتذة', icon: Icons.assignment_ind_rounded),
    SidebarItem(index: 12, title: 'تكليفات المناديب', icon: Icons.assignment_turned_in_rounded),
    SidebarItem(index: 13, title: 'مراقبة الجلسات الحية', icon: Icons.sensors_rounded),
    SidebarItem(index: 14, title: 'سجلات الحضور والغياب', icon: Icons.fact_check_rounded),
    SidebarItem(index: 15, title: 'الاعتمادات اليدوية', icon: Icons.approval_rounded),
    SidebarItem(index: 16, title: 'التقارير والتصدير', icon: Icons.bar_chart_rounded),
    SidebarItem(index: 17, title: 'سجلات التدقيق الأمني', icon: Icons.security_rounded),
    SidebarItem(index: 18, title: 'مصفوفة الصلاحيات', icon: Icons.admin_panel_settings_rounded),
    SidebarItem(index: 19, title: 'إعدادات النظام والعمادة', icon: Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final settingsService = SystemSettingsService();

    return Container(
      width: 260,
      color: AppColors.sidebarBackground,
      child: Column(
        children: [
          // University Brand & Logo Header (Reactive)
          ValueListenableBuilder<SystemSettingsModel>(
            valueListenable: settingsService.settingsNotifier,
            builder: (context, settings, _) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.spacingLG,
                  vertical: AppSpacing.spacingLG,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF1E293B)),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primaryLight,
                      child: Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.textWhite,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacingMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.universityName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textWhite,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            settings.collegeName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Scrollable Sidebar Navigation Items
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.spacingMD,
                horizontal: AppSpacing.spacingSM,
              ),
              itemCount: mainItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (context, idx) {
                final item = mainItems[idx];
                final isSelected = selectedIndex == item.index;

                return InkWell(
                  onTap: () => onItemSelected(item.index),
                  borderRadius: AppSpacing.roundedMD,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacingMD,
                      vertical: AppSpacing.spacingSM + 2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryLight.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: AppSpacing.roundedMD,
                      border: isSelected
                          ? Border.all(
                              color: AppColors.primaryLight.withValues(alpha: 0.4))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.primaryLight
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.spacingMD),
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 13,
                              fontWeight:
                                  isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.textWhite
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
