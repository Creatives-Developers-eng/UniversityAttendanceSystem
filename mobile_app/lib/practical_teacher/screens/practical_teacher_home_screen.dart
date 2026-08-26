import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/storage/app_storage.dart';
import '../../core/theme/app_colors.dart';
import '../models/lab_group_model.dart';
import 'practical_dashboard_view.dart';
import 'lab_groups_view.dart';
import 'lab_session_attendance_screen.dart';

/// Main Practical Teacher Portal Screen with 3 Tabs
class PracticalTeacherHomeScreen extends StatefulWidget {
  const PracticalTeacherHomeScreen({super.key});

  @override
  State<PracticalTeacherHomeScreen> createState() => _PracticalTeacherHomeScreenState();
}

class _PracticalTeacherHomeScreenState extends State<PracticalTeacherHomeScreen> {
  int _currentIndex = 0;
  LabGroupModel? _selectedGroup;

  final List<String> _titles = [
    'بوابة الأستاذ العملي',
    'مجموعات المعامل',
    'رصد وتقييم التجربة',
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

  void _navigateToLabSession(LabGroupModel group) {
    setState(() {
      _selectedGroup = group;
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
            tooltip: 'مزامنة التقييمات',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تمت مزامنة تقييمات وحضور المعامل بنجاح',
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
          PracticalDashboardView(
            onStartExperiment: _navigateToLabSession,
            onViewDetails: _navigateToLabSession,
          ),
          LabGroupsView(
            onStartExperiment: _navigateToLabSession,
            onViewDetails: _navigateToLabSession,
          ),
          LabSessionAttendanceScreen(group: _selectedGroup),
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
            icon: Icon(Icons.meeting_room_outlined),
            activeIcon: Icon(Icons.meeting_room_rounded),
            label: 'المعامل',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.science_outlined),
            activeIcon: Icon(Icons.science_rounded),
            label: 'التجربة',
          ),
        ],
      ),
    );
  }
}
