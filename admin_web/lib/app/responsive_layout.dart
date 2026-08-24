import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'routes/web_routes.dart';
import 'theme.dart';

/// Premium Responsive Web Layout Scaffold for Smart Attendance System
/// Features Glassmorphic Sidebar, Modern Dashboard Widgets, RTL Support & M3 Aesthetics
class ResponsiveLayout extends StatefulWidget {
  final String title;
  final List<String> breadcrumbs;
  final Widget? child;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  const ResponsiveLayout({
    super.key,
    this.title = 'نظرة عامة على النظام',
    this.breadcrumbs = const ['الرئيسية', 'لوحة العمادة'],
    this.child,
    this.selectedIndex = 0,
    this.onDestinationSelected,
  });

  @override
  State<ResponsiveLayout> createState() => _ResponsiveLayoutState();
}

class _ResponsiveLayoutState extends State<ResponsiveLayout> {
  bool _isSidebarExtended = true;
  int _activeNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _activeNavIndex = widget.selectedIndex;
  }

  @override
  void didUpdateWidget(covariant ResponsiveLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      setState(() {
        _activeNavIndex = widget.selectedIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 1024;

    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Row(
        children: [
          // Sleek Glassmorphic Sidebar
          if (isDesktop) _buildSidebar(),

          // Main Layout Area
          Expanded(
            child: Column(
              children: [
                // Top Premium Header
                _buildHeader(),

                // Scrollable Content View
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(AdminTheme.spacingLG),
                      child: widget.child ?? _buildModernDashboardContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Modern Sleek Sidebar Navigation
  Widget _buildSidebar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: _isSidebarExtended ? 270 : 80,
      decoration: BoxDecoration(
        color: AdminTheme.primaryDark,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 15,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo & Branding Header
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingMD),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment:
                  _isSidebarExtended ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AdminTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                    boxShadow: [
                      BoxShadow(
                        color: AdminTheme.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                if (_isSidebarExtended) ...[
                  const SizedBox(width: AdminTheme.spacingMD),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نظام الحضور',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'لوحة العمادة المركزية',
                          style: TextStyle(
                            fontSize: 11,
                            color: AdminTheme.textMuted,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AdminTheme.spacingMD),

          // Navigation Items List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingSM),
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.grid_view_rounded,
                  label: 'نظرة عامة',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.account_balance_rounded,
                  label: 'الأقسام الأكاديمية',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.people_alt_rounded,
                  label: 'إدارة الطلاب',
                  badge: '1,248',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.badge_rounded,
                  label: 'الكادر التدريسي',
                ),
                _buildNavItem(
                  index: 4,
                  icon: Icons.book_rounded,
                  label: 'المقررات والشعب',
                ),
                _buildNavItem(
                  index: 5,
                  icon: Icons.analytics_rounded,
                  label: 'التقارير والإحصائيات',
                ),
                _buildNavItem(
                  index: 6,
                  icon: Icons.shield_rounded,
                  label: 'سجلات التدقيق',
                ),
              ],
            ),
          ),

          // Bottom Toggle & Server Status
          Container(
            padding: const EdgeInsets.all(AdminTheme.spacingMD),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isSidebarExtended
                        ? Icons.keyboard_double_arrow_right_rounded
                        : Icons.keyboard_double_arrow_left_rounded,
                    color: AdminTheme.textMuted,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarExtended = !_isSidebarExtended;
                    });
                  },
                ),
                if (_isSidebarExtended) ...[
                  const SizedBox(width: AdminTheme.spacingSM),
                  const Row(
                    children: [
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: AdminTheme.accentEmerald,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'الخادم متصل',
                        style: TextStyle(
                          fontSize: 12,
                          color: AdminTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Navigation Rail Single Item Unit
  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    String? badge,
  }) {
    final bool isSelected = _activeNavIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
        child: InkWell(
          borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
          onTap: () {
            setState(() {
              _activeNavIndex = index;
            });
            if (widget.onDestinationSelected != null) {
              widget.onDestinationSelected!(index);
            } else {
              context.go(WebRoutes.getRouteFromIndex(index));
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AdminTheme.spacingMD,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              gradient: isSelected ? AdminTheme.primaryGradient : null,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AdminTheme.primary.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : AdminTheme.textMuted,
                  size: 22,
                ),
                if (_isSidebarExtended) ...[
                  const SizedBox(width: AdminTheme.spacingMD),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : AdminTheme.textMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.2)
                            : AdminTheme.secondary.withValues(alpha: 0.15),
                        borderRadius:
                            BorderRadius.circular(AdminTheme.radiusSM),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AdminTheme.secondary,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Top Modern Header Bar
  Widget _buildHeader() {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 900;
    final bool isMedium = screenWidth >= 600;

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: AdminTheme.spacingLG),
      decoration: BoxDecoration(
        color: AdminTheme.surface,
        boxShadow: AdminTheme.softShadow,
      ),
      child: Row(
        children: [
          // Title & Breadcrumbs Path
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AdminTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: widget.breadcrumbs.map((crumb) {
                      final bool isLast = crumb == widget.breadcrumbs.last;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            crumb,
                            style: TextStyle(
                              fontSize: 12,
                              color: isLast
                                  ? AdminTheme.primary
                                  : AdminTheme.textSecondary,
                              fontWeight:
                                  isLast ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                          if (!isLast)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4),
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 14,
                                color: AdminTheme.textSecondary,
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AdminTheme.spacingSM),

          // Search Input Field (Only on desktop / medium screens)
          if (isDesktop)
            Container(
              width: 220,
              height: 40,
              decoration: BoxDecoration(
                color: AdminTheme.background,
                borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                border: Border.all(color: AdminTheme.border),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'بحث في النظام...',
                  hintStyle: TextStyle(fontSize: 13, color: AdminTheme.textMuted),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: AdminTheme.textMuted,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),

          if (isDesktop) const SizedBox(width: AdminTheme.spacingMD),

          // Notifications Bell Button
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: AdminTheme.background,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(color: AdminTheme.border),
            ),
            child: IconButton(
              icon: const Stack(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: AdminTheme.textPrimary,
                    size: 20,
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 3.5,
                      backgroundColor: AdminTheme.error,
                    ),
                  ),
                ],
              ),
              onPressed: () {},
            ),
          ),

          const SizedBox(width: AdminTheme.spacingMD),

          // Admin User Profile Badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AdminTheme.spacingSM,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AdminTheme.background,
              borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
              border: Border.all(color: AdminTheme.border),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: AdminTheme.primary,
                  child: Icon(
                    Icons.person_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                if (isMedium) ...[
                  const SizedBox(width: AdminTheme.spacingSM),
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'مشعل الحاج',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'مسؤول العمادة',
                        style: TextStyle(
                          fontSize: 10,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// High-End Modern Dashboard Content
  Widget _buildModernDashboardContent() {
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

        const SizedBox(height: AdminTheme.spacingXL),

        LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 900;
            final Widget recentSessionsCard = Card(
              child: Padding(
                padding: const EdgeInsets.all(AdminTheme.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.history_toggle_off_rounded,
                          color: AdminTheme.primary,
                        ),
                        const SizedBox(width: AdminTheme.spacingSM),
                        const Expanded(
                          child: Text(
                            'أحدث جلسات الحضور والمزامنة',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AdminTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text('عرض الكل'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AdminTheme.spacingMD),
                    _buildSessionRow(
                      course: 'برمجة شبكات الخادم والعميل',
                      section: 'شعبة A1 - هندسة حاسوب',
                      teacher: 'د. عبد الله الرحبي',
                      status: 'نشطة الآن',
                      statusColor: AdminTheme.success,
                    ),
                    const Divider(height: 1, color: AdminTheme.border),
                    _buildSessionRow(
                      course: 'معمارية النظم الموزعة',
                      section: 'شعبة B2 - تقنية معلومات',
                      teacher: 'د. خالد العمري',
                      status: 'تمت المزامنة',
                      statusColor: AdminTheme.primary,
                    ),
                    const Divider(height: 1, color: AdminTheme.border),
                    _buildSessionRow(
                      course: 'أمن المعلومات والتشفير',
                      section: 'شعبة C1 - أمن سيبراني',
                      teacher: 'د. سارة الحسني',
                      status: 'قيد الإغلاق',
                      statusColor: AdminTheme.warning,
                    ),
                  ],
                ),
              ),
            );

            final Widget serverStatusCard = Card(
              child: Padding(
                padding: const EdgeInsets.all(AdminTheme.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: AdminTheme.secondary,
                        ),
                        SizedBox(width: AdminTheme.spacingSM),
                        Expanded(
                          child: Text(
                            'حالة خادم NestJS و PostgreSQL',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AdminTheme.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AdminTheme.spacingLG),
                    _buildStatusItem(
                      title: 'الخادم المركزي REST API',
                      subtitle: 'NestJS v10 - منفذ 3000',
                      isOk: true,
                    ),
                    const SizedBox(height: AdminTheme.spacingMD),
                    _buildStatusItem(
                      title: 'قاعدة البيانات المركزية',
                      subtitle: 'PostgreSQL 16 - 19 جدول',
                      isOk: true,
                    ),
                    const SizedBox(height: AdminTheme.spacingMD),
                    _buildStatusItem(
                      title: 'بروتوكول المزامنة M2M',
                      subtitle: 'جاهز لاستقبال حزم Sync',
                      isOk: true,
                    ),
                  ],
                ),
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: recentSessionsCard),
                  const SizedBox(width: AdminTheme.spacingLG),
                  Expanded(flex: 1, child: serverStatusCard),
                ],
              );
            } else {
              return Column(
                children: [
                  recentSessionsCard,
                  const SizedBox(height: AdminTheme.spacingLG),
                  serverStatusCard,
                ],
              );
            }
          },
        ),
      ],
    );
  }

  /// Metric Single KPI Box Unit
  Widget _buildKpiCard({
    required String title,
    required String value,
    required String change,
    required bool isPositive,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AdminTheme.spacingLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AdminTheme.spacingSM),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(AdminTheme.radiusMD),
                  ),
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (isPositive ? AdminTheme.success : AdminTheme.error)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
                  ),
                  child: Text(
                    change,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color:
                          isPositive ? AdminTheme.success : AdminTheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AdminTheme.spacingMD),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AdminTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AdminTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionRow({
    required String course,
    required String section,
    required String teacher,
    required String status,
    required Color statusColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AdminTheme.spacingMD),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: statusColor.withValues(alpha: 0.15),
            child: Icon(
              Icons.class_outlined,
              size: 20,
              color: statusColor,
            ),
          ),
          const SizedBox(width: AdminTheme.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                Text(
                  '$section • $teacher',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AdminTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AdminTheme.radiusSM),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem({
    required String title,
    required String subtitle,
    required bool isOk,
  }) {
    return Row(
      children: [
        Icon(
          isOk ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: isOk ? AdminTheme.success : AdminTheme.error,
          size: 20,
        ),
        const SizedBox(width: AdminTheme.spacingMD),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
