import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/constants/storage_keys.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/utils/arabic_numbers.dart';
import 'package:quran/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:quran/features/settings/presentation/cubit/settings_cubit.dart';

import 'helpers/responsive_test_matrix.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Arabic numbers helper', () {
    test('arNum converts digits to Arabic-Indic digits', () {
      expect(arNum(114), '١١٤');
      expect(arNum('2026-05-01'), '٢٠٢٦-٠٥-٠١');
    });
  });

  group('SettingsCubit persistence', () {
    test('defaults to ThemeMode.system and persists changes across restarts',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final repo1 = SharedPrefsSettingsRepository(prefs);
      final cubit1 = SettingsCubit(repo1);
      expect(cubit1.state.themeMode, ThemeMode.system);
      expect(cubit1.state.quranFontSize, 29);

      await cubit1.setThemeMode(ThemeMode.dark);
      await cubit1.setQuranFontSize(34);
      expect(prefs.getString(StorageKeys.theme), 'dark');
      expect(prefs.getDouble(StorageKeys.font), 34);

      // Simulate restart with fresh repository + cubit reading same prefs.
      final repo2 = SharedPrefsSettingsRepository(prefs);
      final cubit2 = SettingsCubit(repo2);
      expect(cubit2.state.themeMode, ThemeMode.dark);
      expect(cubit2.state.quranFontSize, 34);

      await cubit1.close();
      await cubit2.close();
    });
  });

  group('Adaptive navigation across window sizes', () {
    Future<void> pumpAppAtSize(WidgetTester tester, Size size) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(SharedPrefsSettingsRepository(prefs));
      final router = AppRouter.createRouter();

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        WardApp(router: router, settingsCubit: cubit),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('compact uses bottom NavigationBar', (tester) async {
      await pumpAppAtSize(tester, const Size(360, 800));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('medium uses collapsed NavigationRail', (tester) async {
      await pumpAppAtSize(tester, const Size(600, 960));
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
    });

    testWidgets('expanded uses extended NavigationRail', (tester) async {
      await pumpAppAtSize(tester, const Size(1280, 800));
      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
    });
  });

  group('Every route opens cleanly', () {
    testWidgets('primary tabs and all 10 More routes open', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(SharedPrefsSettingsRepository(prefs));
      final router = AppRouter.createRouter();

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(WardApp(router: router, settingsCubit: cubit));
      await tester.pump();

      final routesAndTitles = <(String, String)>[
        (AppRoutes.home, AppStrings.navHome),
        (AppRoutes.quran, AppStrings.navQuran),
        (AppRoutes.azkar, AppStrings.navAzkar),
        (AppRoutes.prayer, AppStrings.navPrayer),
        (AppRoutes.more, AppStrings.navMore),
        (AppRoutes.mushaf, AppStrings.destMushaf),
        (AppRoutes.reading, AppStrings.destReading),
        (AppRoutes.duas, AppStrings.destDuas),
        (AppRoutes.seerah, AppStrings.destSeerah),
        (AppRoutes.podcasts, AppStrings.destPodcasts),
        (AppRoutes.tasbeeh, AppStrings.destTasbeeh),
        (AppRoutes.khatma, AppStrings.destKhatma),
        (AppRoutes.stats, AppStrings.destStats),
        (AppRoutes.saved, AppStrings.destSaved),
        (AppRoutes.settings, AppStrings.destSettings),
        (AppRoutes.designGallery, AppStrings.designGalleryTitle),
      ];

      for (final (route, title) in routesAndTitles) {
        router.go(route);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(tester.takeException(), isNull, reason: 'Failed on route $route');
        expect(find.text(title), findsWidgets);
      }
    });
  });

  group('Responsive matrix tests (no overflow or exceptions)', () {
    testWidgets('Home placeholder passes matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(tester, initialRoute: AppRoutes.home);
    });

    testWidgets('More screen passes matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(tester, initialRoute: AppRoutes.more);
    });

    testWidgets('Settings screen passes matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.settings,
      );
    });

    testWidgets('Design Gallery passes matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.designGallery,
      );
    });
  });
}
