import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/features/azkar/domain/models/azkar_category.dart';
import 'package:quran/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:quran/features/duas/presentation/cubit/duas_cubit.dart';
import 'package:quran/features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/responsive_test_matrix.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AzkarCubit persistence, verbatim notes/urls & midnight reset', () {
    test('loads all 17 categories verbatim with notes and verified URLs',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PrefsService(await SharedPreferences.getInstance());
      final loader = StaticDataLoader();
      final cubit = AzkarCubit(
        staticDataLoader: loader,
        prefsService: prefs,
        clock: () => DateTime(2026, 12, 6, 10, 0),
        observeLifecycle: false,
      );
      await cubit.init();

      expect(cubit.state.catalog.keys, containsAll(AzkarCategoryMeta.all.map((e) => e.key)));
      final allItems = cubit.state.catalog.values.expand((e) => e).toList();
      expect(allItems.any((e) => e.note != null && e.note!.isNotEmpty), isTrue);
      expect(allItems.any((e) => e.url.contains('sunnah.com')), isTrue);
      expect(allItems.any((e) => e.url.contains('quran.com')), isTrue);
      expect(allItems.any((e) => e.url.contains('hisnmuslim')), isTrue);

      await cubit.close();
    });

    test('persists counters across restarts and resets automatically on a new day',
        () async {
      SharedPreferences.setMockInitialValues({});
      final rawPrefs = await SharedPreferences.getInstance();
      final prefs = PrefsService(rawPrefs);
      final loader = StaticDataLoader();
      var currentNow = DateTime(2026, 12, 6, 23, 55);

      final cubit1 = AzkarCubit(
        staticDataLoader: loader,
        prefsService: prefs,
        clock: () => currentNow,
        observeLifecycle: false,
      );
      await cubit1.init();

      final ikhlas =
          cubit1.state.catalog['morning']!.firstWhere((e) => e.id == 'm-ikhlas');
      await cubit1.incrementDhikr(ikhlas);
      await cubit1.incrementDhikr(ikhlas);
      expect(cubit1.state.countFor('m-ikhlas'), 2);
      await cubit1.completeDhikr(
        cubit1.state.catalog['morning']!.firstWhere((e) => e.id == 'm-ayatul'),
      );
      expect(cubit1.state.summary.morningCompleted, 1);
      await cubit1.close();

      // Same day restart -> counters survive!
      final cubit2 = AzkarCubit(
        staticDataLoader: loader,
        prefsService: prefs,
        clock: () => currentNow,
        observeLifecycle: false,
      );
      await cubit2.init();
      expect(cubit2.state.countFor('m-ikhlas'), 2);
      expect(cubit2.state.summary.morningCompleted, 1);

      // Advance clock past midnight -> automatic daily reset!
      currentNow = DateTime(2026, 12, 7, 0, 5);
      await cubit2.checkNewDayAndRefresh();
      expect(cubit2.state.countFor('m-ikhlas'), 0);
      expect(cubit2.state.summary.morningCompleted, 0);
      expect(cubit2.state.progressDate, '2026-12-07');
      await cubit2.close();
    });
  });

  group('DuasCubit categories and tashkeel-agnostic normalized search', () {
    test('searches both with and without tashkeel and includes all daily categories',
        () async {
      final cubit = DuasCubit(staticDataLoader: StaticDataLoader());
      await cubit.init();

      expect(cubit.state.filteredItems.length, 18);
      for (final cat in AzkarCategoryMeta.duaSituationCategories) {
        expect(cubit.state.categoryLabels.containsKey(cat.key), isTrue);
      }

      // Search without tashkeel vs with tashkeel
      cubit.setQuery('لا تزغ قلوبنا');
      final plainCount = cubit.state.filteredItems.length;
      expect(plainCount, greaterThan(0));

      cubit.setQuery('لَا تُزِغْ قُلُوبَنَا');
      expect(cubit.state.filteredItems.length, plainCount);

      // Filter by wudu / travel categories
      cubit.setQuery('');
      cubit.selectCategory('travel');
      expect(cubit.state.filteredItems, isNotEmpty);

      await cubit.close();
    });
  });

  group('TasbeehCubit persistence, target reaching & reset', () {
    test('persists count & target across restart and resets cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = PrefsService(await SharedPreferences.getInstance());

      final c1 = TasbeehCubit(prefsService: prefs);
      await c1.setTarget(33);
      for (var i = 0; i < 33; i++) {
        await c1.increment();
      }
      expect(c1.state.count, 33);
      expect(c1.state.justCompletedTarget, isTrue);
      expect(c1.state.ringProgress, 1.0);
      await c1.close();

      // Simulate restart
      final c2 = TasbeehCubit(prefsService: prefs);
      expect(c2.state.count, 33);
      expect(c2.state.target, 33);

      await c2.setTarget(0);
      expect(c2.state.targetSubtitle, 'عدّ مفتوح');
      await c2.reset();
      expect(c2.state.count, 0);
      await c2.close();
    });
  });

  group('Task 7 screens pass full 42-case responsive matrix', () {
    testWidgets('AzkarScreen passes full responsive matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.azkar,
      );
      getIt.reset();
    });

    testWidgets('DuasScreen passes full responsive matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.duas,
      );
      getIt.reset();
    });

    testWidgets('TasbeehScreen passes full responsive matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.tasbeeh,
      );
      getIt.reset();
    });
  });
}
