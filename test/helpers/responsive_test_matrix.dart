import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/theme/ward_theme.dart';
import 'package:quran/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:quran/features/settings/presentation/cubit/settings_cubit.dart';

/// All required viewport sizes from the Design System & Responsive rules.
const List<Size> kMatrixViewportSizes = [
  Size(360, 640),
  Size(360, 800),
  Size(412, 915),
  Size(600, 960),
  Size(800, 1280),
  Size(1280, 800),
  Size(800, 360),
];

/// Required text scale factors.
const List<double> kMatrixTextScales = [1.0, 1.3, 2.0];

/// Required theme modes.
const List<ThemeMode> kMatrixThemeModes = [ThemeMode.light, ThemeMode.dark];

/// Pumps [buildWidget] across the full 7 sizes × 3 text scales × 2 themes matrix
/// and fails if any RenderFlex overflow or uncaught exception occurs.
Future<void> expectNoOverflowAcrossMatrix(
  WidgetTester tester, {
  required Widget Function(ThemeMode themeMode) buildWidget,
}) async {
  for (final size in kMatrixViewportSizes) {
    for (final textScale in kMatrixTextScales) {
      for (final themeMode in kMatrixThemeModes) {
        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          errors.add(details);
        };

        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;

        try {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: TextScaler.linear(textScale),
              ),
              child: buildWidget(themeMode),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));

          final exception = tester.takeException();
          expect(
            exception,
            isNull,
            reason:
                'Uncaught exception at size=$size, scale=$textScale, theme=$themeMode: $exception',
          );
          expect(
            errors,
            isEmpty,
            reason:
                'FlutterError/overflow at size=$size, scale=$textScale, theme=$themeMode: '
                '${errors.map((e) => e.exceptionAsString()).join('\n')}',
          );
        } finally {
          FlutterError.onError = previousOnError;
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        }
      }
    }
  }
}

/// Pumps a full [WardApp] at [initialRoute] across the entire responsive matrix.
Future<void> expectRouteCleanAcrossMatrix(
  WidgetTester tester, {
  required String initialRoute,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  await expectNoOverflowAcrossMatrix(
    tester,
    buildWidget: (themeMode) {
      final repo = SharedPrefsSettingsRepository(prefs);
      final cubit = SettingsCubit(repo)..setThemeMode(themeMode);
      final router = AppRouter.createRouter(initialLocation: initialRoute);
      return WardApp(
        router: router,
        settingsCubit: cubit,
      );
    },
  );
}

/// Helper to wrap a standalone widget inside Ward's RTL Arabic theme for matrix testing.
Widget wrapWithWardTheme({
  required Widget child,
  required ThemeMode themeMode,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: WardTheme.light,
    darkTheme: WardTheme.dark,
    themeMode: themeMode,
    builder: (context, widget) => Directionality(
      textDirection: TextDirection.rtl,
      child: widget ?? const SizedBox.shrink(),
    ),
    home: child,
  );
}
