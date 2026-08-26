import 'package:flutter/material.dart';

/// Breadcrumb item representation for web header navigation
class BreadcrumbItem {
  final String label;
  final String? route;
  final IconData? icon;

  const BreadcrumbItem({
    required this.label,
    this.route,
    this.icon,
  });
}

/// Route Metadata defining titles, icons, and permissions
class RouteMetadata {
  final String path;
  final String titleAr;
  final IconData icon;
  final String? requiredPermission;

  const RouteMetadata({
    required this.path,
    required this.titleAr,
    required this.icon,
    this.requiredPermission,
  });
}

/// WebRoutes: Central Route Definitions, URL Paths, and Breadcrumbs Builder
class WebRoutes {
  // Authentication Routes
  static const String login = '/login';

  // Core Management Routes
  static const String dashboard = '/';
  static const String dashboardAlias = '/dashboard';
  static const String departments = '/departments';
  static const String academicYears = '/academic-years';
  static const String semesters = '/semesters';
  static const String courses = '/courses';
  static const String sections = '/sections';
  static const String students = '/students';
  static const String teachers = '/teachers';
  static const String delegates = '/delegates';
  static const String activationCodes = '/activation-codes';
  static const String enrollments = '/enrollments';
  static const String teacherAssignments = '/teacher-assignments';
  static const String delegateAssignments = '/delegate-assignments';
  static const String sessions = '/sessions';
  static const String attendance = '/attendance';
  static const String manualApprovals = '/manual-approvals';
  static const String reports = '/reports';
  static const String auditLogs = '/audit-logs';
  static const String permissions = '/permissions';
  static const String settings = '/settings';

  /// All registered route paths
  static const List<String> allRoutes = [
    login,
    dashboard,
    dashboardAlias,
    departments,
    academicYears,
    semesters,
    courses,
    sections,
    students,
    teachers,
    delegates,
    activationCodes,
    enrollments,
    teacherAssignments,
    delegateAssignments,
    sessions,
    attendance,
    manualApprovals,
    reports,
    auditLogs,
    permissions,
    settings,
  ];

  /// Metadata map for all system routes
  static const Map<String, RouteMetadata> routeMetadataMap = {
    login: RouteMetadata(
      path: login,
      titleAr: 'تسجيل الدخول الإداري',
      icon: Icons.lock_outline_rounded,
    ),
    dashboard: RouteMetadata(
      path: dashboard,
      titleAr: 'لوحة المؤشرات المركزية',
      icon: Icons.dashboard_rounded,
      requiredPermission: 'VIEW_DASHBOARD',
    ),
    
    departments: RouteMetadata(
      path: departments,
      titleAr: 'إدارة الأقسام الأكاديمية',
      icon: Icons.account_balance_rounded,
      requiredPermission: 'MANAGE_DEPARTMENTS',
    ),
    academicYears: RouteMetadata(
      path: academicYears,
      titleAr: 'إدارة الأعوام الجامعية',
      icon: Icons.calendar_month_rounded,
      requiredPermission: 'MANAGE_ACADEMIC_YEARS',
    ),
    semesters: RouteMetadata(
      path: semesters,
      titleAr: 'إدارة الفصول الدراسية',
      icon: Icons.date_range_rounded,
      requiredPermission: 'MANAGE_SEMESTERS',
    ),
    courses: RouteMetadata(
      path: courses,
      titleAr: 'دليل المقررات الدراسية',
      icon: Icons.menu_book_rounded,
      requiredPermission: 'MANAGE_COURSES',
    ),
    sections: RouteMetadata(
      path: sections,
      titleAr: 'إدارة الشعب الدراسية',
      icon: Icons.groups_rounded,
      requiredPermission: 'MANAGE_SECTIONS',
    ),
    students: RouteMetadata(
      path: students,
      titleAr: 'سجل الطلاب الأكاديمي',
      icon: Icons.people_outline_rounded,
      requiredPermission: 'MANAGE_STUDENTS',
    ),
    teachers: RouteMetadata(
      path: teachers,
      titleAr: 'هيئة التدريس والمساعدين',
      icon: Icons.school_rounded,
      requiredPermission: 'MANAGE_TEACHERS',
    ),
    delegates: RouteMetadata(
      path: delegates,
      titleAr: 'مناديب القاعات والفرق',
      icon: Icons.badge_outlined,
      requiredPermission: 'MANAGE_DELEGATES',
    ),
    activationCodes: RouteMetadata(
      path: activationCodes,
      titleAr: 'رموز تفعيل الأجهزة',
      icon: Icons.qr_code_rounded,
      requiredPermission: 'MANAGE_ACTIVATION_CODES',
    ),
    enrollments: RouteMetadata(
      path: enrollments,
      titleAr: 'قوائم تسجيل الطلاب',
      icon: Icons.how_to_reg_rounded,
      requiredPermission: 'MANAGE_ENROLLMENTS',
    ),
    teacherAssignments: RouteMetadata(
      path: teacherAssignments,
      titleAr: 'تكليفات الأساتذة',
      icon: Icons.assignment_ind_rounded,
      requiredPermission: 'MANAGE_TEACHER_ASSIGNMENTS',
    ),
    delegateAssignments: RouteMetadata(
      path: delegateAssignments,
      titleAr: 'تكليفات المناديب',
      icon: Icons.assignment_turned_in_rounded,
      requiredPermission: 'MANAGE_DELEGATE_ASSIGNMENTS',
    ),
    sessions: RouteMetadata(
      path: sessions,
      titleAr: 'مراقبة الجلسات الحية',
      icon: Icons.sensors_rounded,
      requiredPermission: 'MONITOR_SESSIONS',
    ),
    attendance: RouteMetadata(
      path: attendance,
      titleAr: 'سجلات الحضور والغياب',
      icon: Icons.fact_check_rounded,
      requiredPermission: 'VIEW_ATTENDANCE',
    ),
    manualApprovals: RouteMetadata(
      path: manualApprovals,
      titleAr: 'الاعتمادات اليدوية',
      icon: Icons.verified_user_rounded,
      requiredPermission: 'MANUAL_APPROVALS',
    ),
    reports: RouteMetadata(
      path: reports,
      titleAr: 'التقارير والإحصائيات ',
      icon: Icons.analytics_rounded,
      requiredPermission: 'VIEW_REPORTS',
    ),
    auditLogs: RouteMetadata(
      path: auditLogs,
      titleAr: 'سجل العمليات والأمان',
      icon: Icons.security_rounded,
      requiredPermission: 'VIEW_AUDIT_LOGS',
    ),
    permissions: RouteMetadata(
      path: permissions,
      titleAr: ' الأدوار والصلاحيات',
      icon: Icons.admin_panel_settings_rounded,
      requiredPermission: 'MANAGE_PERMISSIONS',
    ),
    settings: RouteMetadata(
      path: settings,
      titleAr: 'إعدادات النظام ',
      icon: Icons.settings_rounded,
      requiredPermission: 'SUPER_ADMIN',
    ),
  };

  /// Builds Breadcrumb trail for any current route
  static List<BreadcrumbItem> getBreadcrumbs(String path) {
    if (path == login) {
      return const [BreadcrumbItem(label: 'تسجيل الدخول', route: login)];
    }

    final trail = <BreadcrumbItem>[
      const BreadcrumbItem(
        label: 'الرئيسية',
        route: dashboard,
        icon: Icons.home_rounded,
      ),
    ];

    final meta = routeMetadataMap[path];
    if (meta != null && path != dashboard && path != dashboardAlias) {
      trail.add(BreadcrumbItem(
        label: meta.titleAr,
        route: meta.path,
        icon: meta.icon,
      ));
    }

    return trail;
  }
}
