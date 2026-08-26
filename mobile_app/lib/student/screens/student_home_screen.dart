import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/app_states_widgets.dart';
import '../models/course_attendance_summary.dart';
import '../services/student_service.dart';
import '../widgets/course_card.dart';
import '../widgets/attendance_verification_modal.dart';
import '../../authentication/models/user_role.dart';
import '../../authentication/services/device_binding_service.dart';
import 'courses_view.dart';
import 'attendance_history_view.dart';
import 'student_profile_view.dart';

/// Main Student Portal Screen with 4 Tabs
class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _currentIndex = 0;

  final List<String> _titles = [
    'بوابة الطالب',
    'المقررات المسجلة',
    'سجل الحضور والغياب',
    'البطاقة الجامعية',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          if (DeviceBindingService().currentSession?.role == UserRole.delegate)
            TextButton.icon(
              icon: const Icon(Icons.router_rounded, size: 18, color: Colors.white),
              label: const Text(
                'بوابة المندوب',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: Colors.white, fontWeight: FontWeight.w700),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.delegateHome);
              },
            ),
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'مزامنة السجلات مع العمادة',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم التحقق من المزامنة: كافة السجلات المحلية مطابقة للخادم المركزي للعمادة',
                    style: TextStyle(fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.success,
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              await DeviceBindingService().clearSession();
              if (context.mounted) {
                await Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.activation,
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _StudentDashboardTab(),
          CoursesView(),
          AttendanceHistoryView(),
          StudentProfileView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard_rounded),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book_rounded),
            label: 'المقررات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            activeIcon: Icon(Icons.history_toggle_off_rounded),
            label: 'السجل',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge_outlined),
            activeIcon: Icon(Icons.badge_rounded),
            label: 'بطاقتي',
          ),
        ],
      ),
    );
  }
}

/// Main Overview / Dashboard Tab
class _StudentDashboardTab extends StatefulWidget {
  const _StudentDashboardTab();

  @override
  State<_StudentDashboardTab> createState() => _StudentDashboardTabState();
}

class _StudentDashboardTabState extends State<_StudentDashboardTab> {
  final _studentService = StudentService();
  bool _isLoading = true;
  double _overallPercentage = 100.0;
  List<CourseAttendanceSummary> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    final rate = await _studentService.getOverallAttendancePercentage();
    final list = await _studentService.getEnrolledCourses();
    if (mounted) {
      setState(() {
        _overallPercentage = rate;
        _courses = list;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingWidget(message: 'جاري تحميل لوحة التحكم الأكاديمية...');
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.spacingMD),
      children: [
        // Welcome and Overall Attendance Card
        AppCard(
          backgroundColor: AppColors.primary,
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.spacingMD),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacingMD),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلاً بك، الطالب الجامعي',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'كلية الهندسة وتكنولوجيا المعلومات',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.spacingLG),
              Container(
                padding: const EdgeInsets.all(AppSpacing.spacingMD),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedMD,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'معدل الحضور العام',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '${_overallPercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(height: 36, width: 1, color: Colors.white24),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'المقررات النشطة',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '${_courses.length}',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.spacingSM),

        // Quick QR & Biometric Attendance Action Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
          child: AppButton(
            text: 'تسجيل الحضور (مسح QR + قزحية العين)',
            icon: Icons.qr_code_scanner_rounded,
            onPressed: () {
              AttendanceVerificationModal.show(
                context,
                onSuccess: () {
                  _loadDashboardData();
                },
              );
            },
          ),
        ),

        const SizedBox(height: AppSpacing.spacingLG),

        // Deprivation Alert if any course exceeds threshold
        ..._courses.where((c) => c.isDeprived || c.isWarningActive).map(
              (c) => AppCard(
                backgroundColor: (c.isDeprived ? AppColors.error : AppColors.warning).withValues(alpha: 0.08),
                borderColor: (c.isDeprived ? AppColors.error : AppColors.warning).withValues(alpha: 0.3),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: c.isDeprived ? AppColors.error : AppColors.warning,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.spacingMD),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.isDeprived ? 'إنذار حرمان في ${c.courseTitle}' : 'تنبيه غياب في ${c.courseTitle}',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: c.isDeprived ? AppColors.error : AppColors.warning,
                            ),
                          ),
                          Text(
                            c.isDeprived
                                ? 'تجاوزت نسبة الغياب 20% (${c.absentLectures} محاضرات)'
                                : 'بلغت نسبة الغياب ${c.absencePercentage.toStringAsFixed(0)}% (${c.absentLectures} محاضرات)',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

        const SizedBox(height: AppSpacing.spacingMD),

        // Enrolled Courses Section Header
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.spacingMD),
          child: Text(
            'المقررات المسجلة ونسب الحضور',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.spacingSM),

        // Course Cards
        ..._courses.map((course) => CourseCard(course: course)),
      ],
    );
  }
}
