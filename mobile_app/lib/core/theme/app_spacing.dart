import 'package:flutter/material.dart';

/// Official Spacing and Radius Tokens as defined in `team_package/prompts/shared/UI_UX_SYSTEM.md`
/// Owner: PROJECT LEADER
abstract class AppSpacing {
  // Spacing values
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0; // Standard content padding
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;

  // Insets
  static const EdgeInsets paddingXS = EdgeInsets.all(spacingXS);
  static const EdgeInsets paddingSM = EdgeInsets.all(spacingSM);
  static const EdgeInsets paddingMD = EdgeInsets.all(spacingMD);
  static const EdgeInsets paddingLG = EdgeInsets.all(spacingLG);
  static const EdgeInsets paddingXL = EdgeInsets.all(spacingXL);

  // Border Radius values
  static const double radiusSM = 8.0;  // Input fields, small badges
  static const double radiusMD = 12.0; // Standard cards, action buttons
  static const double radiusLG = 16.0; // Floating modals, dialogs
  static const double radiusXL = 24.0; // Bottom sheets, rounded hero cards

  // BorderRadius objects
  static const BorderRadius roundedSM = BorderRadius.all(Radius.circular(radiusSM));
  static const BorderRadius roundedMD = BorderRadius.all(Radius.circular(radiusMD));
  static const BorderRadius roundedLG = BorderRadius.all(Radius.circular(radiusLG));
  static const BorderRadius roundedXL = BorderRadius.all(Radius.circular(radiusXL));
}
