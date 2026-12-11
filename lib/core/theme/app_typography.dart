import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Khmer-first typography scale for SalonBookingKH.
/// Uses Noto Sans Khmer with 1.55 line height to prevent subscript
/// (ជើងអក្សរ) and vowel clipping, and Reddit Mono for codes/OTP/KHQR.
abstract final class AppTypography {
  static const double khmerLineHeight = 1.55;

  static TextStyle get displayLarge => GoogleFonts.notoSansKhmer(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: khmerLineHeight,
        letterSpacing: -0.4,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineLarge => GoogleFonts.notoSansKhmer(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: khmerLineHeight,
        letterSpacing: -0.25,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineMedium => GoogleFonts.notoSansKhmer(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: khmerLineHeight,
        letterSpacing: -0.15,
        color: AppColors.onSurface,
      );

  static TextStyle get titleLarge => GoogleFonts.notoSansKhmer(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: khmerLineHeight,
        color: AppColors.onSurface,
      );

  static TextStyle get titleMedium => GoogleFonts.notoSansKhmer(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: khmerLineHeight,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyLarge => GoogleFonts.notoSansKhmer(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: khmerLineHeight,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyMedium => GoogleFonts.notoSansKhmer(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: khmerLineHeight,
        color: AppColors.onSurface,
      );

  static TextStyle get bodySmall => GoogleFonts.notoSansKhmer(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: khmerLineHeight,
        color: AppColors.onSurfaceMuted,
      );

  static TextStyle get labelLarge => GoogleFonts.notoSansKhmer(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: khmerLineHeight,
        color: AppColors.onSurface,
      );

  static TextStyle get labelMedium => GoogleFonts.notoSansKhmer(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: khmerLineHeight,
        color: AppColors.onSurfaceMuted,
      );

  static TextStyle get labelSmall => GoogleFonts.notoSansKhmer(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: khmerLineHeight,
        color: AppColors.onSurfaceMuted,
      );

  static TextStyle mono({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.onSurface,
  }) =>
      GoogleFonts.redditMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.4,
        color: color,
      );

  static TextTheme get textTheme => TextTheme(
        displayLarge: displayLarge,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      );
}
