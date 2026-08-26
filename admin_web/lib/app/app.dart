import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'theme.dart';
import 'responsive_layout.dart';
import '../features/auth/admin_login_view.dart';
import '../features/auth/auth_controller.dart';
import '../shared/widgets/admin_shell_layout.dart';

/// Root application widget for Admin Web Dashboard
class AdminWebApp extends StatefulWidget {
  const AdminWebApp({super.key});

  @override
  State<AdminWebApp> createState() => _AdminWebAppState();
}

class _AdminWebAppState extends State<AdminWebApp> {
  final _authController = AuthController();

  @override
  void initState() {
    super.initState();
    _authController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'نظام الحضور الجامعي الذكي - لوحة تحكم المسؤول',
      theme: AdminTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: _authController.isAuthenticated
            ? ResponsiveLayout(
                desktopView: AdminShellLayout(onLogout: _authController.logout),
                tabletView: AdminShellLayout(onLogout: _authController.logout),
                mobileView: AdminShellLayout(onLogout: _authController.logout),
              )
            : AdminLoginView(
                authController: _authController,
                onLoginSuccess: () => setState(() {}),
              ),
      ),
    );
  }
}
