import 'package:flutter/material.dart';

/// ILCKL / DET brand palette and spacing tokens.
class AppTokens {
  AppTokens._();

  static const Color navyPrimary = Color(0xFF0F2C59);
  static const Color navyDark = Color(0xFF0A1D3B);
  static const Color navySurfaceDark = Color(0xFF12233E);
  static const Color navyContainerDark = Color(0xFF1B3358);

  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFE5C158);
  /// Darkened gold/bronze for WCAG AA text contrast on white/light surfaces.
  static const Color goldTextLight = Color(0xFF7A5C00);

  static const Color emeraldSuccess = Color(0xFF059669);
  static const Color emeraldBgLight = Color(0xFFECFDF5);
  static const Color emeraldBgDark = Color(0xFF064E3B);

  static const Color amberWarning = Color(0xFFD97706);
  static const Color amberTextLight = Color(0xFF92400E);
  static const Color amberBgLight = Color(0xFFFFFBEB);
  static const Color amberBgDark = Color(0xFF78350F);

  static const Color roseError = Color(0xFFE11D48);
  static const Color roseBgLight = Color(0xFFFFF1F2);
  static const Color roseBgDark = Color(0xFF881337);

  static const Color surfaceLight = Color(0xFFF6F8FB);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFD5DCE6);

  static const Color surfaceDark = Color(0xFF081426);
  static const Color borderDark = Color(0xFF283E61);

  static const double minTouchTarget = 48.0;
  static const double radiusSm = 10.0;
  static const double radiusMd = 14.0;
  static const double radiusLg = 20.0;

  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 24.0;

  static const double tabletBreakpoint = 600.0;
  static const double wideTabletBreakpoint = 840.0;
}
