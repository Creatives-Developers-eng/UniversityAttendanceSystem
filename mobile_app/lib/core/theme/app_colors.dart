import 'package:flutter/material.dart';

/// Official Shared Color Tokens as defined in `team_package/prompts/shared/UI_UX_SYSTEM.md`
/// Owner: PROJECT LEADER
abstract class AppColors {
  /// Primary Deep Indigo - For main action buttons, active navigation, and AppBars
  static const Color primary = Color(0xFF1E3A8A);

  /// Primary Light - For active elements, selections, and focus rings
  static const Color primaryLight = Color(0xFF3B82F6);

  /// Secondary Teal Accent - For badges, positive highlights, and accents
  static const Color secondary = Color(0xFF0D9488);

  /// Surface Light - Card background and container surface in Light Mode
  static const Color surface = Color(0xFFFFFFFF);

  /// Surface Dark - Card background and container surface in Dark Mode
  static const Color surfaceDark = Color(0xFF1F2937);

  /// Background Light - Overall screen background (Slate 50)
  static const Color background = Color(0xFFF8FAFC);

  /// Background Dark - Overall screen background in Dark Mode (Slate 900)
  static const Color backgroundDark = Color(0xFF111827);

  /// Text Primary - High contrast main text color
  static const Color textPrimary = Color(0xFF0F172A);

  /// Text Primary Dark - High contrast main text color in Dark Mode
  static const Color textPrimaryDark = Color(0xFFF8FAFC);

  /// Text Secondary - Subtitles, hints, and muted descriptions
  static const Color textSecondary = Color(0xFF64748B);

  /// Text Secondary Dark - Subtitles and muted descriptions in Dark Mode
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  /// Error Red - Deprived status, errors, and critical warnings
  static const Color error = Color(0xFFDC2626);

  /// Success Green - Verified attendance, success badges, and active states
  static const Color success = Color(0xFF16A34A);

  /// Warning Amber - Medium absence warnings, pending verifications
  static const Color warning = Color(0xFFD97706);

  /// Border - Card, table, and input field borders
  static const Color border = Color(0xFFE2E8F0);

  /// Border Dark - Card and input field borders in Dark Mode
  static const Color borderDark = Color(0xFF374151);
}
