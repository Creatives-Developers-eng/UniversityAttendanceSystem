import 'package:flutter/material.dart';
import '../../app/routes.dart';
import '../../core/storage/app_storage.dart';
import '../../core/theme/app_colors.dart';
import '../models/delegate_session_model.dart';
import 'delegate_dashboard_view.dart';
import 'live_session_view.dart';
import 'delegate_attendance_sheet.dart';

/// Main Delegate Portal Screen with 3 Tabs
class DelegateHomeScreen extends StatefulWidget {
  const DelegateHomeScreen({super.key});

  @override
  State<DelegateHomeScreen> createState() => _DelegateHomeScreenState();
}

class _DelegateHomeScreenState extends State<DelegateHomeScreen> {
  int _currentIndex = 0;
  DelegateSessionModel? _selectedSession;

  final List<String> _titles = [
    'بوابة المندوب',
    'البث الحي للجلسة',
    'كشف الحضور والطلاب',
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

  void _navigateToLiveSession(DelegateSessionModel session) {
    setState(() {
      _selectedSession = session;
      _currentIndex = 1;
    });
  }

  void _navigateToRoster(DelegateSessionModel session) {
    setState(() {
      _selectedSession = session;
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
            icon: const Icon(Icons.school_rounded),
            tooltip: 'التبديل إلى بوابة الطالب',
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.studentHome);
            },
          ),
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            tooltip: 'المزامنة مع الخادم',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تمت مزامنة بيانات الجلسات بنجاح',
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
          DelegateDashboardView(
            onOpenLiveSession: _navigateToLiveSession,
            onOpenRosterSheet: _navigateToRoster,
          ),
          LiveSessionView(
            initialSession: _selectedSession,
            onSessionClosed: () {
              setState(() => _currentIndex = 0);
            },
          ),
          DelegateAttendanceSheet(session: _selectedSession),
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
            icon: Icon(Icons.sensors_rounded),
            activeIcon: Icon(Icons.sensors_rounded),
            label: 'البث الحي',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline_rounded),
            activeIcon: Icon(Icons.people_rounded),
            label: 'الكشف',
          ),
        ],
      ),
    );
  }
}
