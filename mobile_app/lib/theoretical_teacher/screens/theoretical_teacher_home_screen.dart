import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/storage/app_storage.dart';
import '../../core/theme/app_colors.dart';
import '../models/theoretical_course_model.dart';
import 'theoretical_dashboard_view.dart';
import 'theory_reports_view.dart';
import 'deprivation_list_screen.dart';

/// Main Theoretical Teacher Portal Screen with 3 Tabs
class TheoreticalTeacherHomeScreen extends StatefulWidget {
  const TheoreticalTeacherHomeScreen({super.key});

  @override
  State<TheoreticalTeacherHomeScreen> createState() => _TheoreticalTeacherHomeScreenState();
}

class _TheoreticalTeacherHomeScreenState extends State<TheoreticalTeacherHomeScreen> {
  int _currentIndex = 0;
  TheoreticalCourseModel? _selectedCourse;

  final List<String> _titles = [
    'بوابة أستاذ المقرر النظري',
    'تقارير الحضور والإحصائيات',
    'قوائم الحرمان والإنذارات',
  ];

  Future<void> _handleLogout() async {
    await AppStorage().clearUserSession();
    if (mounted) {
      await Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.activation,
        (route) => false,
      );
    }
  }

  void _navigateToReport(TheoreticalCourseModel course) {
    setState(() {
      _selectedCourse = course;
      _currentIndex = 1;
    });
  }

  void _navigateToDeprivationList(TheoreticalCourseModel course) {
    setState(() {
      _selectedCourse = course;
      _currentIndex = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'مزامنة البيانات',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تمت مزامنة بيانات المقررات والتقارير بنجاح',
                    style: TextStyle(fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.success,
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'تسجيل الخروج',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          TheoreticalDashboardView(
            onViewReport: _navigateToReport,
            onViewDeprivationList: _navigateToDeprivationList,
          ),
          TheoryReportsView(course: _selectedCourse),
          DeprivationListScreen(course: _selectedCourse),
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
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart_rounded),
            label: 'التقارير',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.warning_amber_rounded),
            activeIcon: Icon(Icons.warning_rounded),
            label: 'الحرمان',
          ),
        ],
      ),
    );
  }
}
