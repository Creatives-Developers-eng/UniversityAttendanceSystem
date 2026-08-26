import 'package:flutter/material.dart';

/// Screen size breakpoints for responsive web dashboard
class WebBreakpoints {
  static const double mobileMax = 768.0;
  static const double tabletMax = 1024.0;
  static const double desktopMin = 1025.0;
}

/// ResponsiveLayout Widget: Adapts between Desktop, Tablet, and Mobile views
class ResponsiveLayout extends StatelessWidget {
  final Widget desktopView;
  final Widget? tabletView;
  final Widget? mobileView;

  const ResponsiveLayout({
    super.key,
    required this.desktopView,
    this.tabletView,
    this.mobileView,
  });

  /// Check if the screen is Mobile
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width <= WebBreakpoints.mobileMax;

  /// Check if the screen is Tablet
  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width > WebBreakpoints.mobileMax &&
      MediaQuery.of(context).size.width <= WebBreakpoints.tabletMax;

  /// Check if the screen is Desktop
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width > WebBreakpoints.tabletMax;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > WebBreakpoints.tabletMax) {
          return desktopView;
        } else if (constraints.maxWidth > WebBreakpoints.mobileMax) {
          return tabletView ?? desktopView;
        } else {
          return mobileView ?? tabletView ?? desktopView;
        }
      },
    );
  }
}
