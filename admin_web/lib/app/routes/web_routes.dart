import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_state.dart';
import '../../features/auth/presentation/admin_login_view.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../responsive_layout.dart';
import '../theme.dart';
import 'route_guards.dart';

/// Central Web Routing System for Admin Dashboard
/// Implements GoRouter 14.x with ShellRoute layout integration and AdminAuthGuard protection
class WebRoutes {
  WebRoutes._();

  // Route Path Constants
  static const String root = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String departments = '/departments';
  static const String students = '/students';
  static const String teachers = '/teachers';
  static const String courses = '/courses';
  static const String reports = '/reports';
  static const String auditLogs = '/audit-logs';
  static const String sessions = '/sessions';
  static const String academicYears = '/academic-years';
  static const String semesters = '/semesters';
  static const String sections = '/sections';
  static const String activationCodes = '/activation-codes';
  static const String manualAttendance = '/manual-attendance';
  static const String permissions = '/permissions';
  static const String assignments = '/assignments';

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNav');
  static final GlobalKey<NavigatorState> shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shellNav');

  /// Resolves Page Title based on Route Path
  static String getTitle(String path) {
    switch (path) {
      case dashboard:
      case root:
        return 'نظرة عامة على النظام';
      case departments:
        return 'إدارة الأقسام الأكاديمية';
      case students:
        return 'إدارة الطلاب والشعب';
      case teachers:
        return 'إدارة الكادر التدريسي';
      case courses:
        return 'إدارة المقررات والشعب الأكاديمية';
      case reports:
        return 'التقارير العامة والإحصائيات';
      case auditLogs:
        return 'سجلات التدقيق وأمن النظام';
      case sessions:
        return 'مراقبة جلسات الحضور الحية';
      case academicYears:
        return 'إدارة الأعوام الدراسية';
      case semesters:
        return 'إدارة الفصول الدراسية';
      case sections:
        return 'إدارة الشعب الدراسية';
      case activationCodes:
        return 'رموز تفعيل الأجهزة والطلاب';
      case manualAttendance:
        return 'اعتماد الحضور اليدوي';
      case permissions:
        return 'الصلاحيات والأدوار الإدارية';
      case assignments:
        return 'إسناد المدرسين والمندوبين';
      default:
        return 'لوحة العمادة المركزية';
    }
  }

  /// Resolves Breadcrumbs List based on Route Path
  static List<String> getBreadcrumbs(String path) {
    switch (path) {
      case dashboard:
      case root:
        return const ['الرئيسية', 'لوحة العمادة', 'نظرة عامة'];
      case departments:
        return const ['الرئيسية', 'الهيكل الأكاديمي', 'الأقسام الأكاديمية'];
      case students:
        return const ['الرئيسية', 'إدارة المستخدمين', 'الطلاب'];
      case teachers:
        return const ['الرئيسية', 'إدارة المستخدمين', 'الكادر التدريسي'];
      case courses:
        return const ['الرئيسية', 'الهيكل الأكاديمي', 'المقررات الدراسية'];
      case reports:
        return const ['الرئيسية', 'التحليلات', 'التقارير والإحصائيات'];
      case auditLogs:
        return const ['الرئيسية', 'الأمان والتتبع', 'سجلات التدقيق'];
      case sessions:
        return const ['الرئيسية', 'الحضور المباشر', 'مراقبة الجلسات'];
      case academicYears:
        return const ['الرئيسية', 'إعدادات النظام', 'الأعوام الدراسية'];
      case semesters:
        return const ['الرئيسية', 'إعدادات النظام', 'الفصول الدراسية'];
      case sections:
        return const ['الرئيسية', 'الهيكل الأكاديمي', 'الشعب الدراسية'];
      case activationCodes:
        return const ['الرئيسية', 'الأمان والربط', 'رموز التفعيل'];
      case manualAttendance:
        return const ['الرئيسية', 'طلب المعالجة', 'اعتماد الحضور اليدوي'];
      case permissions:
        return const ['الرئيسية', 'الأمان والصلاحيات', 'الأدوار الإدارية'];
      case assignments:
        return const ['الرئيسية', 'إدارة التكليفات', 'إسناد المدرسين والمندوبين'];
      default:
        return const ['الرئيسية', 'لوحة العمادة'];
    }
  }

  /// Resolves Sidebar Selected Index based on Route Path
  static int getSelectedIndex(String path) {
    switch (path) {
      case dashboard:
      case root:
        return 0;
      case departments:
      case academicYears:
      case semesters:
        return 1;
      case students:
      case activationCodes:
        return 2;
      case teachers:
      case assignments:
        return 3;
      case courses:
      case sections:
        return 4;
      case reports:
      case manualAttendance:
        return 5;
      case auditLogs:
      case permissions:
        return 6;
      default:
        return 0;
    }
  }

  /// Maps Sidebar Navigation Index back to Route Path
  static String getRouteFromIndex(int index) {
    switch (index) {
      case 0:
        return dashboard;
      case 1:
        return departments;
      case 2:
        return students;
      case 3:
        return teachers;
      case 4:
        return courses;
      case 5:
        return reports;
      case 6:
        return auditLogs;
      default:
        return dashboard;
    }
  }

  /// Master Router Configuration Instance
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: dashboard,
    refreshListenable: AdminAuthState.instance,
    redirect: (context, state) => AdminAuthGuard().redirect(context, state),
    routes: [
      // Authentication Unprotected Route
      GoRoute(
        path: login,
        builder: (context, state) => const AdminLoginView(),
      ),

      // Protected Web Shell Routing Group
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          final String currentLocation = state.matchedLocation;
          return ResponsiveLayout(
            title: getTitle(currentLocation),
            breadcrumbs: getBreadcrumbs(currentLocation),
            selectedIndex: getSelectedIndex(currentLocation),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: root,
            redirect: (context, state) => dashboard,
          ),
          GoRoute(
            path: dashboard,
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: departments,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الأقسام الأكاديمية',
              description: 'إضافة، تعديل، وعرض الكليات والأقسام التابعة للجامعة.',
              icon: Icons.account_balance_rounded,
            ),
          ),
          GoRoute(
            path: students,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الطلاب والشعب',
              description: 'إدارة سجلات الطلاب، الاستيراد الجماعي، وربط البصمات والأجهزة.',
              icon: Icons.people_alt_rounded,
            ),
          ),
          GoRoute(
            path: teachers,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الكادر التدريسي',
              description: 'إدارة بيانات أعضاء الهيئة التدريسية وإسناد المقررات.',
              icon: Icons.badge_rounded,
            ),
          ),
          GoRoute(
            path: courses,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة المقررات والشعب',
              description: 'تحديد المواد الدراسية والشعب والقاعات المخصصة.',
              icon: Icons.book_rounded,
            ),
          ),
          GoRoute(
            path: reports,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'التقارير والإحصائيات الإدارية',
              description: 'استخراج تقارير الحضور والغياب بصيغ PDF و CSV.',
              icon: Icons.analytics_rounded,
            ),
          ),
          GoRoute(
            path: auditLogs,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'سجلات التدقيق والأمان',
              description: 'متابعة كافة العمليات والإحداثيات الأمنية داخل النظام.',
              icon: Icons.shield_rounded,
            ),
          ),
          GoRoute(
            path: sessions,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'مراقبة الجلسات الحية',
              description: 'متابعة المحاضرات النشطة في القاعات الدراسية لحظة بلحظة.',
              icon: Icons.sensors_rounded,
            ),
          ),
          GoRoute(
            path: academicYears,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الأعوام الدراسية',
              description: 'إدارة وتفعيل الأعوام الأكاديمية في النظام.',
              icon: Icons.calendar_today_rounded,
            ),
          ),
          GoRoute(
            path: semesters,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الفصول الدراسية',
              description: 'إدارة وتفعيل الفصول الدراسية (الترم الأول / الثاني).',
              icon: Icons.date_range_rounded,
            ),
          ),
          GoRoute(
            path: sections,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الشعب الدراسية',
              description: 'إنشاء وضبط الشعب الدراسية للدفعة الأكاديمية.',
              icon: Icons.meeting_room_rounded,
            ),
          ),
          GoRoute(
            path: activationCodes,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'رموز تفعيل الأجهزة',
              description: 'توليد ومتابعة رموز التفعيل للهواتف والأجهزة المعتمدة.',
              icon: Icons.qr_code_2_rounded,
            ),
          ),
          GoRoute(
            path: manualAttendance,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'اعتماد الحضور اليدوي',
              description: 'مراجعة واعتماد أو رفض طلبات تصحيح الحضور المقدمة.',
              icon: Icons.fact_check_rounded,
            ),
          ),
          GoRoute(
            path: permissions,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إدارة الصلاحيات والأدوار',
              description: 'ضبط الأدوار والصلاحيات للمسؤولين والمشرفين.',
              icon: Icons.admin_panel_settings_rounded,
            ),
          ),
          GoRoute(
            path: assignments,
            builder: (context, state) => const _FeatureModuleView(
              moduleName: 'إسناد المدرسين والمندوبين',
              description: 'ربط المحاضرين ومندوبي الدفع بالشعب الدراسية.',
              icon: Icons.assignment_ind_rounded,
            ),
          ),
        ],
      ),
    ],
  );
}


/// Generic Feature Module View Placeholder complying with 5 System States & M3 Standard Tokens
class _FeatureModuleView extends StatelessWidget {
  final String moduleName;
  final String description;
  final IconData icon;

  const _FeatureModuleView({
    required this.moduleName,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Module Header Banner
        Container(
          padding: const EdgeInsets.all(AdminTheme.spacingXL),
          decoration: BoxDecoration(
            color: AdminTheme.surface,
            borderRadius: BorderRadius.circular(AdminTheme.radiusXL),
            border: Border.all(color: AdminTheme.border),
            boxShadow: AdminTheme.softShadow,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AdminTheme.spacingMD),
                decoration: BoxDecoration(
                  gradient: AdminTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AdminTheme.radiusLG),
                ),
                child: Icon(icon, color: Colors.white, size: 32),
              ),
              const SizedBox(width: AdminTheme.spacingLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moduleName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إضافة جديد'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AdminTheme.spacingXL),

        // Module State Placeholder Grid
        Container(
          height: 350,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AdminTheme.surface,
            borderRadius: BorderRadius.circular(AdminTheme.radiusXL),
            border: Border.all(color: AdminTheme.border),
            boxShadow: AdminTheme.softShadow,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 64,
                  color: AdminTheme.primary.withOpacity(0.3),
                ),
                const SizedBox(height: AdminTheme.spacingMD),
                Text(
                  'محيط وحدة $moduleName',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: AdminTheme.spacingXS),
                const Text(
                  'جاهزة للربط مع الـ API والخدمات في المهام البرمجية التالية.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AdminTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
