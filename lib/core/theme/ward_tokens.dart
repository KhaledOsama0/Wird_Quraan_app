import 'package:flutter/material.dart';

import 'ward_colors.dart';

/// Design system spacing tokens (`4, 8, 12, 16, 24, 32, 48` only).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Design system corner radii (`small 10`, `medium 16`, `large 22`).
abstract final class AppRadius {
  static const double small = 10;
  static const double medium = 16;
  static const double large = 22;
  static const double pill = 999;

  static const BorderRadius smallAll = BorderRadius.all(Radius.circular(small));
  static const BorderRadius mediumAll =
      BorderRadius.all(Radius.circular(medium));
  static const BorderRadius largeAll = BorderRadius.all(Radius.circular(large));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Design system layout and touch-target constants.
abstract final class AppDimensions {
  static const double minTapTarget = 48;
  static const double maxReadingWidth = 720;
  static const double maxDashboardWidth = 1100;
  static const double maxDialogWidth = 560;
  static const double navigationRailWidth = 80;
  static const double gridCardMinExtent = 340;
  static const double borderThin = 1;
  static const double borderMedium = 1.5;
  static const double borderFocus = 2;
}

/// Shadows ported from `--shadow-sm`, `--shadow`, and `--shadow-lg` in `style.css`.
abstract final class AppShadows {
  static List<BoxShadow> sm(WardColors colors) => [
        BoxShadow(
          color: colors.shadowColor.withValues(alpha: colors.isDark ? 0.24 : 0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> medium(WardColors colors) => [
        BoxShadow(
          color: colors.shadowColor.withValues(alpha: colors.isDark ? 0.32 : 0.09),
          blurRadius: 48,
          offset: const Offset(0, 18),
        ),
      ];

  static List<BoxShadow> large(WardColors colors) => [
        BoxShadow(
          color: colors.shadowLargeColor
              .withValues(alpha: colors.isDark ? 0.36 : 0.24),
          blurRadius: 64,
          offset: const Offset(0, 24),
        ),
      ];
}
