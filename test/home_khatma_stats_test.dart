import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/constants/storage_keys.dart';
import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/prefs_models.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/features/home/presentation/cubit/home_cubit.dart';
import 'package:quran/features/khatma/presentation/cubit/khatma_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/responsive_test_matrix.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KhatmaCubit plan targets, manual logging, undo & web JSON persistence',
      () {
    test('calculates daily target and remaining days across all 4 plans (15/30/60/90)',
        () async {
      SharedPreferences.setMockInitialValues({});
      final rawPrefs = await SharedPreferences.getInstance();
      final prefs = PrefsService(rawPrefs);
      final cubit = KhatmaCubit(
        prefsService: prefs,
        clock: () => DateTime(2026, 12, 6),
      );

      expect(cubit.state.days, 30);
      expect(cubit.state.dailyTargetPages, 21);

      await cubit.setPlanDays(15);
      expect(cubit.state.dailyTargetPages, 41);
      expect(cubit.state.daysRemaining, 15);

      await cubit.setPlanDays(60);
      expect(cubit.state.dailyTargetPages, 11);

      await cubit.setPlanDays(90);
      expect(cubit.state.dailyTargetPages, 7);

      // Log 20 pages, check exact web JSON shape & weekly history & undo
      await cubit.addKhatmaPages(20);
      expect(cubit.state.pages, 20);
      expect(cubit.state.remainingPages, 584);
      expect(cubit.state.canUndo, isTrue);
      expect(cubit.state.weeklyHistory['2026-12-06'], 20);

      final savedJson =
          jsonDecode(rawPrefs.getString(StorageKeys.khatma)!) as Map<String, dynamic>;
      expect(savedJson, {
        'days': 90,
        'pages': 20,
        'daily': 20,
        'date': '2026-12-06',
      });

      await cubit.undoLastAdd();
      expect(cubit.state.pages, 0);
      expect(cubit.state.weeklyHistory['2026-12-06'], isNull);

      await cubit.addKhatmaPages(700);
      expect(cubit.state.pages, 604);
      expect(cubit.state.isCompleted, isTrue);

      await cubit.resetPlan();
      expect(cubit.state.pages, 0);
      expect(cubit.state.isCompleted, isFalse);
      await cubit.close();
    });
  });

  group('HomeCubit deterministic daily verse & reading bookmark refresh', () {
    test('picks deterministic daily verse per date and updates reading state',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PrefsService(await SharedPreferences.getInstance());
      final loader = StaticDataLoader();

      final cDay1 = HomeCubit(
        staticDataLoader: loader,
        prefsService: prefs,
        clock: () => DateTime(2026, 12, 6),
      );
      await cDay1.init();

      final cDay1Again = HomeCubit(
        staticDataLoader: loader,
        prefsService: prefs,
        clock: () => DateTime(2026, 12, 6),
      );
      await cDay1Again.init();
      expect(cDay1.state.currentVerse, cDay1Again.state.currentVerse);

      cDay1.nextDailyVerse();
      expect(cDay1.state.currentVerse, isNot(cDay1Again.state.currentVerse));

      await prefs.setBookmark(
        const ReadingBookmark(surah: 2, ayah: 255, page: 42),
      );
      cDay1.refreshReadingState();
      expect(cDay1.state.bookmark?.page, 42);
      expect(cDay1.state.bookmark?.ayah, 255);

      await cDay1.close();
      await cDay1Again.close();
    });
  });

  group('Task 8 screens pass full 42-case responsive matrix', () {
    testWidgets('HomeScreen passes matrix with live bookmark & prayer data',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.home,
        seedPrefs: (prefs) async {
          await prefs.setBookmark(
            const ReadingBookmark(surah: 1, ayah: 1, page: 1),
          );
          await prefs.setKhatmaProgress(
            const KhatmaProgress(
              days: 30,
              pages: 64,
              daily: 10,
              date: '2026-12-06',
            ),
          );
        },
      );
      getIt.reset();
    });

    testWidgets('KhatmaScreen passes full responsive matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.khatma,
      );
      getIt.reset();
    });

    testWidgets('StatsScreen passes full responsive matrix with weekly data',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.stats,
        seedPrefs: (prefs) async {
          await prefs.setKhatmaProgress(
            const KhatmaProgress(
              days: 30,
              pages: 100,
              daily: 20,
              date: '2026-12-06',
            ),
          );
          await prefs.setKhatmaWeeklyHistory({'2026-12-06': 20});
        },
      );
      getIt.reset();
    });
  });
}
