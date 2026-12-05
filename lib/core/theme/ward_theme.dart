import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ward_colors.dart';
import 'ward_tokens.dart';
import 'ward_typography.dart';

/// Builds complete Material 3 Light and Dark themes for Ward (وِرد).
abstract final class WardTheme {
  static ThemeData get light => _build(
        colors: WardColors.light,
        colorScheme: WardColors.lightColorScheme,
        brightness: Brightness.light,
      );

  static ThemeData get dark => _build(
        colors: WardColors.dark,
        colorScheme: WardColors.darkColorScheme,
        brightness: Brightness.dark,
      );

  /// Edge-to-edge system bar style tailored to the active theme brightness.
  static SystemUiOverlayStyle systemOverlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? WardColors.dark : WardColors.light;
    return SystemUiOverlayStyle(
      statusBarColor: colors.transparent,
      statusBarIconBrightness: Brightness.light, // Top AppBar is dark forest
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: colors.transparent,
      systemNavigationBarDividerColor: colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build({
    required WardColors colors,
    required ColorScheme colorScheme,
    required Brightness brightness,
  }) {
    final textTheme = WardTypography.buildTextTheme(colors);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: WardTypography.uiFontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.paper,
      textTheme: textTheme,
      extensions: [colors],
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: AppDimensions.borderThin,
        space: AppSpacing.lg,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.appBarBg,
        foregroundColor: colors.appBarFg,
        elevation: 0,
        scrolledUnderElevation: 2,
        shadowColor: colors.shadowColor,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colors.appBarFg,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: colors.appBarFg),
        actionsIconTheme: IconThemeData(color: colors.goldLight),
        systemOverlayStyle: systemOverlayStyleFor(brightness),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        indicatorColor: colors.gold.withValues(alpha: colors.isDark ? 0.24 : 0.22),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (colors.isDark ? colors.goldLight : colors.forest)
                : colors.muted,
            size: 24,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected
                ? (colors.isDark ? colors.goldLight : colors.heading)
                : colors.muted,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.gold.withValues(alpha: colors.isDark ? 0.24 : 0.22),
        useIndicator: true,
        minWidth: AppDimensions.navigationRailWidth,
        selectedIconTheme: IconThemeData(
          color: colors.isDark ? colors.goldLight : colors.forest,
          size: 24,
        ),
        unselectedIconTheme: IconThemeData(
          color: colors.muted,
          size: 24,
        ),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: colors.isDark ? colors.goldLight : colors.heading,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.muted,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeAll,
          side: BorderSide(
            color: colors.line,
            width: AppDimensions.borderThin,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: colors.transparent,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        minVerticalPadding: AppSpacing.sm,
        iconColor: colors.goldDeep,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.mediumAll,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceAlt,
        selectedColor: colors.gold.withValues(alpha: 0.22),
        disabledColor: colors.surfaceAlt.withValues(alpha: 0.5),
        side: BorderSide(
          color: colors.goldDeep,
          width: AppDimensions.borderThin,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.pillAll,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(color: colors.heading),
        secondaryLabelStyle:
            textTheme.labelMedium?.copyWith(color: colors.heading),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.forest;
          }
          return colors.muted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.gold;
          }
          return colors.surfaceAlt;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.goldDeep;
          }
          return colors.muted;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colors.goldDeep,
        inactiveTrackColor: colors.surfaceAlt,
        thumbColor: colors.gold,
        overlayColor: colors.gold.withValues(alpha: 0.2),
        valueIndicatorColor: colors.forest,
        valueIndicatorTextStyle:
            textTheme.labelSmall?.copyWith(color: colors.goldLight),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        modalBackgroundColor: colors.surface,
        showDragHandle: true,
        dragHandleColor: colors.goldDeep,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.vertical(
            top: Radius.circular(AppRadius.large),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.largeAll,
          side: BorderSide(
            color: colors.line,
            width: AppDimensions.borderThin,
          ),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.muted),
        labelStyle: textTheme.labelMedium?.copyWith(color: colors.muted),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mediumAll,
          borderSide: BorderSide(
            color: colors.goldDeep,
            width: AppDimensions.borderThin,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumAll,
          borderSide: BorderSide(
            color: colors.goldDeep,
            width: AppDimensions.borderThin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumAll,
          borderSide: BorderSide(
            color: colors.gold,
            width: AppDimensions.borderFocus,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumAll,
          borderSide: BorderSide(
            color: colors.error,
            width: AppDimensions.borderThin,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mediumAll,
          borderSide: BorderSide(
            color: colors.error,
            width: AppDimensions.borderFocus,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.forest,
        contentTextStyle: textTheme.labelLarge?.copyWith(
          color: colors.appBarFg,
        ),
        actionTextColor: colors.goldLight,
        behavior: SnackBarBehavior.floating,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.pillAll,
          side: BorderSide(
            color: colors.goldLight.withValues(alpha: 0.35),
            width: AppDimensions.borderThin,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.gold,
          foregroundColor: colors.forest,
          minimumSize: const Size(
            AppDimensions.minTapTarget,
            AppDimensions.minTapTarget,
          ),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mediumAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.heading,
          minimumSize: const Size(
            AppDimensions.minTapTarget,
            AppDimensions.minTapTarget,
          ),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          side: BorderSide(
            color: colors.goldDeep,
            width: AppDimensions.borderThin,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mediumAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.isDark ? colors.goldLight : colors.forest,
          minimumSize: const Size(
            AppDimensions.minTapTarget,
            AppDimensions.minTapTarget,
          ),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.smallAll,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTapTarget,
            AppDimensions.minTapTarget,
          ),
        ),
      ),
    );
  }
}
