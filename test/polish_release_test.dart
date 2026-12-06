import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/features/audio/data/audio_downloads_repository.dart';
import 'package:quran/features/audio/domain/audio_focus_coordinator.dart';
import 'package:quran/features/audio/domain/ward_audio_engine.dart';
import 'package:quran/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:quran/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:quran/features/home/presentation/cubit/home_cubit.dart';
import 'package:quran/features/khatma/presentation/cubit/khatma_cubit.dart';
import 'package:quran/features/mushaf/domain/mushaf_metadata.dart';
import 'package:quran/features/podcasts/presentation/cubit/podcasts_radio_cubit.dart';
import 'package:quran/features/seerah/presentation/cubit/seerah_cubit.dart';
import 'package:quran/features/settings/presentation/screens/privacy_screen.dart';

import 'helpers/responsive_test_matrix.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Khatma math unit verification', () {
    test('calculates daily targets for 15/30/60/90 plans, clamps at 604, supports undo and reset',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PrefsService(await SharedPreferences.getInstance());
      final cubit = KhatmaCubit(prefsService: prefs);

      final expectedDaily = <int, int>{
        15: (MushafMetadata.totalPages / 15).ceil(), // 41
        30: (MushafMetadata.totalPages / 30).ceil(), // 21
        60: (MushafMetadata.totalPages / 60).ceil(), // 11
        90: (MushafMetadata.totalPages / 90).ceil(), // 7
      };

      for (final entry in expectedDaily.entries) {
        await cubit.setPlanDays(entry.key);
        expect(cubit.state.days, entry.key);
        expect(cubit.state.dailyTargetPages, entry.value);
      }

      // Add pages and clamp at 604
      await cubit.setPlanDays(30);
      await cubit.addKhatmaPages(600);
      expect(cubit.state.pages, 600);
      expect(cubit.state.remainingPages, 4);

      await cubit.addKhatmaPages(25);
      expect(cubit.state.pages, MushafMetadata.totalPages);
      expect(cubit.state.isCompleted, isTrue);

      await cubit.undoLastAdd();
      expect(cubit.state.pages, 600);
      expect(cubit.state.isCompleted, isFalse);

      await cubit.resetPlan();
      expect(cubit.state.pages, 0);
      expect(cubit.state.days, 30);

      await cubit.close();
    });
  });

  group('Sustained 5-minute simulated audio stream stability', () {
    test('handles 1,500 rapid position ticks (5 minutes @ 200ms) cleanly without unbounded state or error',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PrefsService(await SharedPreferences.getInstance());
      final engine = TestFakeAudioEngine();
      final tempDir =
          await Directory.systemTemp.createTemp('ward_audio_soak_');
      addTearDown(() async {
        await engine.dispose();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: Dio()),
        rootDirectoryProvider: () async => tempDir.path,
      );

      final cubit = AudioCubit(
        engine: engine,
        timingsRepository: TestFakeTimingsRepository(),
        quranRepository: TestFakeQuranRepository(),
        downloadsRepository: downloads,
        prefsService: prefs,
        focusCoordinator: AudioFocusCoordinator(),
      );

      await cubit.init();
      await cubit.togglePlayback();

      // 1,500 x 200ms = 300,000ms (5 minutes)
      for (var i = 1; i <= 1500; i++) {
        engine.pushSnapshot(
          engine.currentSnapshot.copyWith(
            playing: true,
            status: AudioEngineStatus.ready,
            position: Duration(milliseconds: i * 200),
          ),
        );
      }
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.playing, isTrue);
      expect(cubit.state.position, const Duration(minutes: 5));
      expect(cubit.state.timingRows.length, 3);

      await cubit.close();
      await downloads.dispose();
    });
  });

  group('Dedicated Privacy Screen content, links, and responsive matrix', () {
    testWidgets(
        'displays required privacy points, launches external API links, and passes 42-case matrix',
        (tester) async {
      final launched = <Uri>[];
      await registerTestServiceLocator();
      addTearDown(() async => getIt.reset());

      await tester.pumpWidget(
        wrapWithWardTheme(
          themeMode: ThemeMode.light,
          child: PrivacyScreen(
            urlLauncher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pump();

      expect(find.text(AppStrings.privacyScreenTitle), findsWidgets);
      expect(find.textContaining('لا يطلب إنشاء حساب'), findsOneWidget);
      expect(find.textContaining('محليًا على جهازك'), findsWidgets);
      expect(find.textContaining('AlAdhan API'), findsWidgets);
      expect(find.textContaining('MP3Quran'), findsWidgets);

      await tester.ensureVisible(find.text('MP3Quran API'));
      await tester.tap(find.text('MP3Quran API'));
      await tester.pump();
      expect(launched.last.toString(), 'https://www.mp3quran.net/ar/api');

      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: const PrivacyScreen(),
        ),
      );
    });
  });

  group('Smoke tests for every main route', () {
    testWidgets('all 19 main screens mount cleanly without uncaught exceptions',
        (tester) async {
      await registerTestServiceLocator();
      await getIt<HomeCubit>().init();
      await getIt<AzkarCubit>().init();
      await getIt<SeerahCubit>().init();
      await getIt<PodcastsRadioCubit>().init();

      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await getIt.reset();
      });

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);

      final router = AppRouter.createRouter(initialLocation: AppRoutes.home);
      await tester.pumpWidget(WardApp(router: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final routesAndAssertions = <(String, String)>[
        (AppRoutes.home, AppStrings.homeHeroTitle),
        (AppRoutes.quran, AppStrings.navQuran),
        (AppRoutes.quranReaderLocation(1), 'سُورَةُ ٱلْفَاتِحَةِ'),
        (AppRoutes.quranSearch, AppStrings.searchQuranCta),
        (AppRoutes.saved, AppStrings.savedAyahsTitle),
        (AppRoutes.mushaf, AppStrings.destMushaf),
        (AppRoutes.azkar, AppStrings.azkarPageTitle),
        (AppRoutes.duas, AppStrings.duasPageTitle),
        (AppRoutes.tasbeeh, AppStrings.tasbeehPageTitle),
        (AppRoutes.prayer, AppStrings.prayerPageTitle),
        (AppRoutes.more, AppStrings.navMore),
        (AppRoutes.khatma, AppStrings.khatmaPageTitle),
        (AppRoutes.stats, AppStrings.statsPageTitle),
        (AppRoutes.seerah, AppStrings.seerahPageTitle),
        (
          AppRoutes.seerahDetailLocation('birth'),
          'المولد المبارك والنشأة الطاهرة',
        ),
        (AppRoutes.podcasts, AppStrings.podcastsPageTitle),
        (AppRoutes.downloads, AppStrings.destDownloads),
        (AppRoutes.settings, AppStrings.destSettings),
        (AppRoutes.privacy, AppStrings.privacyScreenTitle),
      ];

      expect(routesAndAssertions.length, 19);

      for (final (route, expectedText) in routesAndAssertions) {
        router.go(route);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: 'Failed on $route');
        expect(
          find.text(expectedText),
          findsWidgets,
          reason: 'Expected "$expectedText" on $route',
        );
      }

      // Explicitly unmount the full shell and dispose test router before resetting GetIt.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      router.dispose();
    });
  });
}
