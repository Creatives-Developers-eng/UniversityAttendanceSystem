import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import 'admin_header.dart';
import 'admin_sidebar.dart';
import '../../features/dashboard/dashboard_metrics_view.dart';
import '../../features/departments/departments_view.dart';
import '../../features/academic_years/academic_years_view.dart';
import '../../features/semesters/semesters_view.dart';
import '../../features/courses/courses_view.dart';
import '../../features/sections/sections_view.dart';
import '../../features/students/students_list_view.dart';
import '../../features/teachers/teachers_list_view.dart';
import '../../features/delegates/delegates_view.dart';
import '../../features/activation_codes/activation_codes_view.dart';
import '../../features/enrollments/enrollments_view.dart';
import '../../features/teacher_assignments/teacher_assignments_view.dart';
import '../../features/delegate_assignments/delegate_assignments_view.dart';
import '../../features/sessions_view/sessions_monitor_view.dart';
import '../../features/attendance_view/attendance_records_view.dart';
import '../../features/manual_attendance/manual_approvals_view.dart';
import '../../features/reports/reports_view.dart';
import '../../features/audit_logs/audit_log_view.dart';
import '../../features/permissions/roles_permissions_view.dart';
import '../../features/settings/settings_view.dart';

/// Main Shell Layout combining Sidebar, Header, and active Feature View
class AdminShellLayout extends StatefulWidget {
  final VoidCallback? onLogout;

  const AdminShellLayout({
    super.key,
    this.onLogout,
  });

  @override
  State<AdminShellLayout> createState() => _AdminShellLayoutState();
}

class _AdminShellLayoutState extends State<AdminShellLayout> {
  int _selectedIndex = 0;

  final List<String> _titles = [
    'لوحة المؤشرات والإحصائيات العامة',
    'إدارة الأقسام والكليات الأكاديمية',
    'إدارة السنوات الدراسية الأكاديمية',
    'إدارة الفصول الدراسية (خريف / ربيع / صيف)',
    'إدارة المقررات والمناهج الدراسية',
    'إدارة الشعب الدراسية والقاعات',
    'إدارة الطلاب ومعالم البصمة الحيوية',
    'إدارة الكادر التدريسي والأكاديمي',
    'إدارة مناديب الشعب والمساعدين',
    'إدارة وتوليد رموز تفعيل الأجهزة',
    'تسجيل وتوزيع الطلاب بالشعب',
    'تكليفات الأساتذة بالشعب الدراسية',
    'تكليفات المناديب بالشعب الدراسية',
    'مراقبة الجلسات الحية والبث اللحظي',
    'استعراض سجلات الحضور والغياب التفصيلية',
    'طلبات الاعتماد اليدوي والاستثنائي',
    'استخراج وتصدير التقارير الإحصائية',
    'سجلات التدقيق الأمني ومراقبة النظام',
    'مصفوفة الصلاحيات والأدوار (RBAC)',
    'إعدادات النظام وهيكل العمادة',
  ];

  final List<String> _subtitles = [
    'مؤشرات الأداء المباشرة وجلسات اليوم ونسب الحضور',
    'تعريف الأقسام وتحديد رؤساء الأقسام ورموز الكليات',
    'تنظيم السنوات الأكاديمية وحالة التفعيل (نشطة / مؤرشفة)',
    'تحديد الفصول النشطة وتواريخ البدء والانتهاء',
    'إدارة المقررات وساعات الاعتماد ومتطلبات الحضور',
    'إنشاء الشعب النظرية والعملية وتعيين الطاقة الاستيعابية',
    'إدارة ملفات الطلاب واستيراد الـ CSV وتحديث صور البصمة',
    'إدارة حسابات الأساتذة والبريد الجامعي والصلاحيات',
    'تعيين المناديب المعتمدين لكل شعبة وتتبع تراخيصهم',
    'توليد الرموز المشفرة لربط أجهزة المناديب والطلاب بالخادم',
    'توزيع الطلاب على الشعب وسجلات التسجيل الفصلي',
    'ربط الأساتذة بالشعب النظرية والعملية المقررة',
    'ربط المناديب المعتمدين بإدارة جلسات الشعب المحلية',
    'المتابعة الحية لحالة الخوادم المصغرة والـ Dynamic QR',
    'البحث والفلترة المتقدمة لسجلات الحضور وتدقيق الأوقات',
    'مراجعة وتدقيق أسباب التحضير اليدوي واعتمادها رسمياً',
    'تصدير كشوفات الحضور بصيغ PDF و Excel و CSV',
    'سجل غير قابل للتعديل لكافة العمليات الحساسة والمشرفين',
    'عرض وتخصيص صلاحيات المشرف والأستاذ والمندوب والطالب',
    'تخصيص هوية واسم الجامعة، وإدارة حسابات المشرفين، وتغيير كلمات المرور',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Fixed Navigation Sidebar
          AdminSidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: (index) {
              setState(() => _selectedIndex = index);
            },
          ),

          // Main Content Area with Header
          Expanded(
            child: Column(
              children: [
                AdminHeader(
                  title: _titles[_selectedIndex],
                  subtitle: _subtitles[_selectedIndex],
                  onLogout: widget.onLogout,
                ),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.all(AppSpacing.spacingLG),
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: const [
                        DashboardMetricsView(),
                        DepartmentsView(),
                        AcademicYearsView(),
                        SemestersView(),
                        CoursesView(),
                        SectionsView(),
                        StudentsListView(),
                        TeachersListView(),
                        DelegatesView(),
                        ActivationCodesView(),
                        EnrollmentsView(),
                        TeacherAssignmentsView(),
                        DelegateAssignmentsView(),
                        SessionsMonitorView(),
                        AttendanceRecordsView(),
                        ManualApprovalsView(),
                        ReportsView(),
                        AuditLogView(),
                        RolesPermissionsView(),
                        SettingsView(),
                      ],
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
}
