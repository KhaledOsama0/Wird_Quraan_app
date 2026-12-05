import 'package:flutter/material.dart';

/// Single source of truth for all Ward (وِرد) color tokens,
/// ported faithfully from `reference_web/style.css` (`:root` and `body.dark`).
///
/// No `Color(0x...)` or `Colors.*` literals are allowed outside this file.
@immutable
class WardColors extends ThemeExtension<WardColors> {
  const WardColors({
    required this.isDark,
    required this.paper,
    required this.surface,
    required this.surfaceAlt,
    required this.ink,
    required this.muted,
    required this.line,
    required this.heading,
    required this.gold,
    required this.goldDeep,
    required this.goldLight,
    required this.forest,
    required this.forest2,
    required this.forest3,
    required this.appBarBg,
    required this.appBarFg,
    required this.mushafFrameBg,
    required this.mushafFrameBorder,
    required this.mushafPageTop,
    required this.mushafPageBottom,
    required this.mushafPageBorder,
    required this.mushafPageInsetRing,
    required this.mushafText,
    required this.mushafHeaderText,
    required this.mushafSurahHeading,
    required this.mushafSurahHeadingBorder,
    required this.mushafPageBadgeBg,
    required this.mushafAyahNumber,
    required this.mushafAyahHighlight,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.error,
    required this.onError,
    required this.shadowColor,
    required this.shadowLargeColor,
    required this.transparent,
  });

  final bool isDark;
  final Color paper;
  final Color surface;
  final Color surfaceAlt;
  final Color ink;
  final Color muted;
  final Color line;
  final Color heading;
  final Color gold;
  final Color goldDeep;
  final Color goldLight;
  final Color forest;
  final Color forest2;
  final Color forest3;
  final Color appBarBg;
  final Color appBarFg;

  // Mushaf tokens (.mushaf-*)
  final Color mushafFrameBg;
  final Color mushafFrameBorder;
  final Color mushafPageTop;
  final Color mushafPageBottom;
  final Color mushafPageBorder;
  final Color mushafPageInsetRing;
  final Color mushafText;
  final Color mushafHeaderText;
  final Color mushafSurahHeading;
  final Color mushafSurahHeadingBorder;
  final Color mushafPageBadgeBg;
  final Color mushafAyahNumber;
  final Color mushafAyahHighlight;

  // Status tokens
  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color error;
  final Color onError;

  // Shadow bases
  final Color shadowColor;
  final Color shadowLargeColor;
  final Color transparent;

  /// Light color palette from `:root` in `reference_web/style.css`.
  static const WardColors light = WardColors(
    isDark: false,
    paper: Color(0xFFF7F4EC),
    surface: Color(0xFFFFFDF8),
    surfaceAlt: Color(0xFFEFEADC),
    ink: Color(0xFF1E2E27),
    muted: Color(0xFF5A6A61),
    line: Color(0xFFE4DCC8),
    heading: Color(0xFF0E2821),
    gold: Color(0xFFC6A15B),
    goldDeep: Color(0xFF9D7A37),
    goldLight: Color(0xFFECD9AC),
    forest: Color(0xFF0E2821),
    forest2: Color(0xFF163A30),
    forest3: Color(0xFF1F4D3F),
    appBarBg: Color(0xF00E2821), // #0e2821 at 94%
    appBarFg: Color(0xFFFFFFFF),
    mushafFrameBg: Color(0xFFF3EAD4),
    mushafFrameBorder: Color(0xFFCBB584),
    mushafPageTop: Color(0xFFFFFDF7),
    mushafPageBottom: Color(0xFFFAF5E8),
    mushafPageBorder: Color(0xFFD9CFB7),
    mushafPageInsetRing: Color(0xFFF1EAD8),
    mushafText: Color(0xFF203328),
    mushafHeaderText: Color(0xFF775F35),
    mushafSurahHeading: Color(0xFF846635),
    mushafSurahHeadingBorder: Color(0xFFD6C295),
    mushafPageBadgeBg: Color(0xFFFFFAF0),
    mushafAyahNumber: Color(0xFF886A34),
    mushafAyahHighlight: Color(0x47C6A15B),
    success: Color(0xFF1B6B45),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFF9A5B00),
    onWarning: Color(0xFFFFFFFF),
    error: Color(0xFFB42318),
    onError: Color(0xFFFFFFFF),
    shadowColor: Color(0xFF0E2821),
    shadowLargeColor: Color(0xFF071813),
    transparent: Color(0x00000000),
  );

  /// Dark color palette from `body.dark` in `reference_web/style.css`.
  static const WardColors dark = WardColors(
    isDark: true,
    paper: Color(0xFF0E1915),
    surface: Color(0xFF15241E),
    surfaceAlt: Color(0xFF1B2D25),
    ink: Color(0xFFE4ECE6),
    muted: Color(0xFF9EB0A5),
    line: Color(0xFF2A3E34),
    heading: Color(0xFFEDF2EB),
    gold: Color(0xFFC6A15B),
    goldDeep: Color(0xFFDFC080),
    goldLight: Color(0xFFECD9AC),
    forest: Color(0xFF0E2821),
    forest2: Color(0xFF163A30),
    forest3: Color(0xFF1F4D3F),
    appBarBg: Color(0xF0091410), // #091410 at 94%
    appBarFg: Color(0xFFEDF2EB),
    mushafFrameBg: Color(0xFF1D2922),
    mushafFrameBorder: Color(0xFF463D28),
    mushafPageTop: Color(0xFF17231D),
    mushafPageBottom: Color(0xFF14201A),
    mushafPageBorder: Color(0xFF36473D),
    mushafPageInsetRing: Color(0xFF1E2D25),
    mushafText: Color(0xFFEDE6D4),
    mushafHeaderText: Color(0xFFECD9AC),
    mushafSurahHeading: Color(0xFFECD9AC),
    mushafSurahHeadingBorder: Color(0xFF4F442C),
    mushafPageBadgeBg: Color(0xFF1E2D25),
    mushafAyahNumber: Color(0xFFECD9AC),
    mushafAyahHighlight: Color(0x47C6A15B),
    success: Color(0xFF6EE7A8),
    onSuccess: Color(0xFF0E1915),
    warning: Color(0xFFF7C36A),
    onWarning: Color(0xFF0E1915),
    error: Color(0xFFF29B91),
    onError: Color(0xFF0E1915),
    shadowColor: Color(0xFF000000),
    shadowLargeColor: Color(0xFF000000),
    transparent: Color(0x00000000),
  );

  static ColorScheme get lightColorScheme => ColorScheme(
        brightness: Brightness.light,
        primary: light.forest,
        onPrimary: light.appBarFg,
        primaryContainer: light.forest2,
        onPrimaryContainer: light.goldLight,
        secondary: light.gold,
        onSecondary: light.forest,
        secondaryContainer: light.goldLight,
        onSecondaryContainer: light.forest,
        tertiary: light.forest3,
        onTertiary: light.appBarFg,
        tertiaryContainer: light.surfaceAlt,
        onTertiaryContainer: light.heading,
        error: light.error,
        onError: light.onError,
        surface: light.surface,
        onSurface: light.ink,
        surfaceContainerLowest: light.surface,
        surfaceContainerLow: light.paper,
        surfaceContainer: light.surface,
        surfaceContainerHigh: light.surfaceAlt,
        surfaceContainerHighest: light.surfaceAlt,
        onSurfaceVariant: light.muted,
        outline: light.goldDeep,
        outlineVariant: light.line,
        shadow: light.shadowColor,
        scrim: light.forest,
        inverseSurface: light.forest,
        onInverseSurface: light.appBarFg,
        inversePrimary: light.gold,
      );

  static ColorScheme get darkColorScheme => ColorScheme(
        brightness: Brightness.dark,
        primary: dark.gold,
        onPrimary: dark.forest,
        primaryContainer: dark.forest2,
        onPrimaryContainer: dark.goldLight,
        secondary: dark.goldDeep,
        onSecondary: dark.forest,
        secondaryContainer: dark.surfaceAlt,
        onSecondaryContainer: dark.goldLight,
        tertiary: dark.forest3,
        onTertiary: dark.heading,
        tertiaryContainer: dark.surfaceAlt,
        onTertiaryContainer: dark.heading,
        error: dark.error,
        onError: dark.onError,
        surface: dark.surface,
        onSurface: dark.ink,
        surfaceContainerLowest: dark.paper,
        surfaceContainerLow: dark.paper,
        surfaceContainer: dark.surface,
        surfaceContainerHigh: dark.surfaceAlt,
        surfaceContainerHighest: dark.surfaceAlt,
        onSurfaceVariant: dark.muted,
        outline: dark.goldDeep,
        outlineVariant: dark.line,
        shadow: dark.shadowColor,
        scrim: dark.shadowLargeColor,
        inverseSurface: dark.paper,
        onInverseSurface: dark.forest,
        inversePrimary: dark.forest,
      );

  @override
  WardColors copyWith({
    bool? isDark,
    Color? paper,
    Color? surface,
    Color? surfaceAlt,
    Color? ink,
    Color? muted,
    Color? line,
    Color? heading,
    Color? gold,
    Color? goldDeep,
    Color? goldLight,
    Color? forest,
    Color? forest2,
    Color? forest3,
    Color? appBarBg,
    Color? appBarFg,
    Color? mushafFrameBg,
    Color? mushafFrameBorder,
    Color? mushafPageTop,
    Color? mushafPageBottom,
    Color? mushafPageBorder,
    Color? mushafPageInsetRing,
    Color? mushafText,
    Color? mushafHeaderText,
    Color? mushafSurahHeading,
    Color? mushafSurahHeadingBorder,
    Color? mushafPageBadgeBg,
    Color? mushafAyahNumber,
    Color? mushafAyahHighlight,
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? error,
    Color? onError,
    Color? shadowColor,
    Color? shadowLargeColor,
    Color? transparent,
  }) {
    return WardColors(
      isDark: isDark ?? this.isDark,
      paper: paper ?? this.paper,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      heading: heading ?? this.heading,
      gold: gold ?? this.gold,
      goldDeep: goldDeep ?? this.goldDeep,
      goldLight: goldLight ?? this.goldLight,
      forest: forest ?? this.forest,
      forest2: forest2 ?? this.forest2,
      forest3: forest3 ?? this.forest3,
      appBarBg: appBarBg ?? this.appBarBg,
      appBarFg: appBarFg ?? this.appBarFg,
      mushafFrameBg: mushafFrameBg ?? this.mushafFrameBg,
      mushafFrameBorder: mushafFrameBorder ?? this.mushafFrameBorder,
      mushafPageTop: mushafPageTop ?? this.mushafPageTop,
      mushafPageBottom: mushafPageBottom ?? this.mushafPageBottom,
      mushafPageBorder: mushafPageBorder ?? this.mushafPageBorder,
      mushafPageInsetRing: mushafPageInsetRing ?? this.mushafPageInsetRing,
      mushafText: mushafText ?? this.mushafText,
      mushafHeaderText: mushafHeaderText ?? this.mushafHeaderText,
      mushafSurahHeading: mushafSurahHeading ?? this.mushafSurahHeading,
      mushafSurahHeadingBorder:
          mushafSurahHeadingBorder ?? this.mushafSurahHeadingBorder,
      mushafPageBadgeBg: mushafPageBadgeBg ?? this.mushafPageBadgeBg,
      mushafAyahNumber: mushafAyahNumber ?? this.mushafAyahNumber,
      mushafAyahHighlight: mushafAyahHighlight ?? this.mushafAyahHighlight,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowLargeColor: shadowLargeColor ?? this.shadowLargeColor,
      transparent: transparent ?? this.transparent,
    );
  }

  @override
  WardColors lerp(ThemeExtension<WardColors>? other, double t) {
    if (other is! WardColors) return this;
    return WardColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      paper: Color.lerp(paper, other.paper, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      heading: Color.lerp(heading, other.heading, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldDeep: Color.lerp(goldDeep, other.goldDeep, t)!,
      goldLight: Color.lerp(goldLight, other.goldLight, t)!,
      forest: Color.lerp(forest, other.forest, t)!,
      forest2: Color.lerp(forest2, other.forest2, t)!,
      forest3: Color.lerp(forest3, other.forest3, t)!,
      appBarBg: Color.lerp(appBarBg, other.appBarBg, t)!,
      appBarFg: Color.lerp(appBarFg, other.appBarFg, t)!,
      mushafFrameBg: Color.lerp(mushafFrameBg, other.mushafFrameBg, t)!,
      mushafFrameBorder:
          Color.lerp(mushafFrameBorder, other.mushafFrameBorder, t)!,
      mushafPageTop: Color.lerp(mushafPageTop, other.mushafPageTop, t)!,
      mushafPageBottom:
          Color.lerp(mushafPageBottom, other.mushafPageBottom, t)!,
      mushafPageBorder:
          Color.lerp(mushafPageBorder, other.mushafPageBorder, t)!,
      mushafPageInsetRing:
          Color.lerp(mushafPageInsetRing, other.mushafPageInsetRing, t)!,
      mushafText: Color.lerp(mushafText, other.mushafText, t)!,
      mushafHeaderText:
          Color.lerp(mushafHeaderText, other.mushafHeaderText, t)!,
      mushafSurahHeading:
          Color.lerp(mushafSurahHeading, other.mushafSurahHeading, t)!,
      mushafSurahHeadingBorder: Color.lerp(
        mushafSurahHeadingBorder,
        other.mushafSurahHeadingBorder,
        t,
      )!,
      mushafPageBadgeBg:
          Color.lerp(mushafPageBadgeBg, other.mushafPageBadgeBg, t)!,
      mushafAyahNumber:
          Color.lerp(mushafAyahNumber, other.mushafAyahNumber, t)!,
      mushafAyahHighlight:
          Color.lerp(mushafAyahHighlight, other.mushafAyahHighlight, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      shadowLargeColor:
          Color.lerp(shadowLargeColor, other.shadowLargeColor, t)!,
      transparent: Color.lerp(transparent, other.transparent, t)!,
    );
  }
}

extension WardColorsContext on BuildContext {
  WardColors get colors =>
      Theme.of(this).extension<WardColors>() ?? WardColors.light;
}
