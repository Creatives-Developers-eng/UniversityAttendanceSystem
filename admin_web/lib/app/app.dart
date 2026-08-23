import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'routes/web_routes.dart';
import 'theme.dart';

/// Main Application Entry Widget for Admin Web Dashboard
/// Integrated with GoRouter 14.x navigation & Arabic RTL localization
class AdminWebApp extends StatelessWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'لوحة العمادة - نظام الحضور الجامعي الذكي',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.lightTheme,

      // GoRouter Configuration Instance
      routerConfig: WebRoutes.router,

      // Full Arabic RTL Localization Support
      locale: const Locale('ar', ''),
      supportedLocales: const [
        Locale('ar', ''),
        Locale('en', ''),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
