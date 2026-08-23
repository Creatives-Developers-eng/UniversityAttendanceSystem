import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'responsive_layout.dart';
import 'theme.dart';

/// Main Application Entry Widget for Admin Web Dashboard
class AdminWebApp extends StatelessWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لوحة العمادة - نظام الحضور الجامعي الذكي',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.lightTheme,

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

      // Default Scaffold Layout Home
      home: const ResponsiveLayout(),
    );
  }
}
