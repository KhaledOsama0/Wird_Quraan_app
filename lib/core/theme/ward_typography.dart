import 'package:flutter/material.dart';

import 'ward_colors.dart';

/// Typography scale using locally bundled `Cairo` (UI) and `Amiri` (Quran/Mushaf).
abstract final class WardTypography {
  static const String uiFontFamily = 'Cairo';
  static const String quranFontFamily = 'Amiri';

  static TextTheme buildTextTheme(WardColors colors) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.35,
        color: colors.heading,
      ),
      displayMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.4,
        color: colors.heading,
      ),
      displaySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: colors.heading,
      ),
      headlineLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.45,
        color: colors.heading,
      ),
      headlineMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: colors.heading,
      ),
      headlineSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.5,
        color: colors.heading,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.5,
        color: colors.heading,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.55,
        color: colors.heading,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.55,
        color: colors.heading,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.8,
        color: colors.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.8,
        color: colors.ink,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.75,
        color: colors.muted,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.4,
        color: colors.heading,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.muted,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.muted,
      ),
    );
  }

  /// Quran text style scaled independently by the user's persisted font size.
  static TextStyle quranBody(
    WardColors colors, {
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: quranFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 2.25,
      color: color ?? colors.ink,
    );
  }

  /// Mushaf text style matching `.mushaf-page` / `.mushaf-ayah` in `style.css`.
  static TextStyle mushafBody(
    WardColors colors, {
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: quranFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: 2.4,
      color: color ?? colors.mushafText,
    );
  }
}
