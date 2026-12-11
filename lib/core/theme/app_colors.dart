import 'package:flutter/material.dart';

/// Design system color tokens for SalonBookingKH.
/// Matched to `design_reference/stitch_salonbookingkh_mobile_app_design/*/code.html`.
abstract final class AppColors {
  // Surfaces
  static const Color surface = Color(0xFFFAF5F2);
  static const Color surfaceContainer = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF5F0ED);

  // Brand / Primary
  static const Color primary = Color(0xFFE295A8);
  static const Color onPrimary = Color(0xFF1F1F1F);
  static const Color primarySoft = Color(0xFFF6D6DE);
  static const Color onPrimarySoft = Color(0xFF7D2E46);
  static const Color accentText = Color(0xFF7D2E46);

  // Text & Iconography
  static const Color onSurface = Color(0xFF1F1F1F);
  static const Color onSurfaceMuted = Color(0xFF6E6A6B);

  // Borders & Outlines
  static const Color outline = Color(0xFFE6E2DF);
  static const Color inputBorder = Color(0xFFEFE7E4);
  static const Color outlineVariant = Color(0xFFF3DDE1);

  // Semantic
  static const Color success = Color(0xFF1F502B);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successSoft = Color(0xFFE6F3EA);
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorSoft = Color(0xFFFDEAEA);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningSoft = Color(0xFFFFF4E0);
  static const Color info = Color(0xFF1D4E89);
  static const Color infoSoft = Color(0xFFE8F1FB);

  // Radius scale
  static const double radiusSm = 8.0;
  static const double radiusDefault = 12.0;
  static const double radiusInput = 14.0;
  static const double radiusMd = 16.0;
  static const double radiusCard = 18.0;
  static const double radiusLg = 20.0;
  static const double radiusXl = 24.0;
  static const double radiusPill = 9999.0;
}
