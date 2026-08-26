import 'package:flutter/material.dart';

/// Standard spacing and radius tokens for Admin Web Dashboard
class AppSpacing {
  AppSpacing._();

  // Spacing Units
  static const double spacingXXS = 2.0;
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacing2XL = 48.0;

  // Corner Radii
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 24.0;

  // Border Radius Constants
  static const BorderRadius roundedXS = BorderRadius.all(Radius.circular(radiusXS));
  static const BorderRadius roundedSM = BorderRadius.all(Radius.circular(radiusSM));
  static const BorderRadius roundedMD = BorderRadius.all(Radius.circular(radiusMD));
  static const BorderRadius roundedLG = BorderRadius.all(Radius.circular(radiusLG));
  static const BorderRadius roundedXL = BorderRadius.all(Radius.circular(radiusXL));
}
