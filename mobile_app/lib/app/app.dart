import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';
import '../authentication/screens/activation_screen.dart';
import '../student/screens/student_home_screen.dart';
import '../delegate/screens/delegate_home_screen.dart';
import '../practical_teacher/screens/practical_teacher_home_screen.dart';
import '../theoretical_teacher/screens/theoretical_teacher_home_screen.dart';

/// Main Application Entry Widget
class AttendanceApp extends StatelessWidget {
  const AttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نظام الحضور الجامعي الذكي',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: AppRoutes.activation,
      routes: {
        AppRoutes.initial: (context) => const ActivationScreen(),
        AppRoutes.activation: (context) => const ActivationScreen(),
        AppRoutes.studentHome: (context) => const StudentHomeScreen(),
        AppRoutes.delegateHome: (context) => const DelegateHomeScreen(),
        AppRoutes.practicalTeacherHome: (context) => const PracticalTeacherHomeScreen(),
        AppRoutes.theoreticalTeacherHome: (context) => const TheoreticalTeacherHomeScreen(),
      },
    );
  }
}
