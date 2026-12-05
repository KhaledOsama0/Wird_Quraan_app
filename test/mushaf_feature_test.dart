import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/constants/storage_keys.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/cache_store.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/mushaf/domain/mushaf_metadata.dart';
import 'package:quran/features/mushaf/presentation/cubit/mushaf_cubit.dart';
import 'package:quran/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/mushaf_page.dart';
import 'package:quran/features/quran/domain/models/surah.dart';
import 'package:quran/features/quran/domain/repositories/quran_repository.dart';
import 'package:quran/features/settings/data/shared_prefs_settings_repository.dart';
import 'package:quran/features/settings/presentation/cubit/settings_cubit.dart';

import 'helpers/responsive_test_matrix.dart';

class _TrackingFakeQuranRepo implements QuranRepository {
  final List<int> requestedPages = [];
  bool failNext = false;

  @override
  Future<Result<MushafPage>> getMushafPage(int pageNumber) async {
    requestedPages.add(pageNumber);
    if (failNext) {
      return const Failure('لا يوجد اتصال بالإنترنت.');
    }
    return Success(
      MushafPage(
        pageNumber: pageNumber,
        ayahs: [
          Ayah(
            number: pageNumber * 10 + 1,
            numberInSurah: 1,
            text: 'آية تجريبية صفحة $pageNumber',
            juz: MushafMetadata.juzForPage(pageNumber),
            page: pageNumber,
            surahNumber: pageNumber == 293 ? 18 : 2,
            surahName:
                pageNumber == 293 ? 'سُورَةُ الكَهۡفِ' : 'سُورَةُ البَقَرَةِ',
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<SurahDetail>> getSurah(int surahNumber, {String? edition}) async {
    return Success(
      SurahDetail(
        surah: TestFakeQuranRepository.sampleSurahs[0],
        ayahs: const [],
      ),
    );
  }

  @override
  Future<Result<List<Surah>>> getSurahList() async =>
      Success(TestFakeQuranRepository.sampleSurahs);

  @override
  Future<Result<List<QuranSearchMatch>>> searchQuran(String query) async =>
      const Success([]);
}

class _OfflineToggleAdapter implements HttpClientAdapter {
  bool offline = false;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Offline',
      );
    }
    final match = RegExp(r'/page/(\d+)/quran-uthmani').firstMatch(options.path);
    final page = int.tryParse(match?.group(1) ?? '') ?? 1;
    final payload = jsonEncode({
      'code': 200,
      'status': 'OK',
      'data': {
        'number': page,
        'ayahs': [
          {
            'number': page,
            'numberInSurah': 1,
            'text': 'آية صفحة $page',
            'juz': MushafMetadata.juzForPage(page),
            'page': page,
            'surah': {'number': 2, 'name': 'سُورَةُ البَقَرَةِ'},
          },
        ],
      },
    });
    return ResponseBody.fromString(
      payload,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MushafMetadata', () {
    test('has valid 30 juz and 114 surah starting pages in 1..604', () {
      expect(MushafMetadata.juzStartPages.length, 30);
      expect(MushafMetadata.surahStartPages.length, 114);
      expect(MushafMetadata.juzStartPages.first, 1);
      expect(MushafMetadata.juzStartPages.last, 582);
      expect(MushafMetadata.surahStartPages.first, 1);
      expect(MushafMetadata.surahStartPages.last, 604);
      expect(MushafMetadata.startPageForSurah(18), 293);
      expect(MushafMetadata.juzForPage(1), 1);
      expect(MushafMetadata.juzForPage(21), 1);
      expect(MushafMetadata.juzForPage(22), 2);
      expect(MushafMetadata.juzForPage(582), 30);
      expect(MushafMetadata.juzForPage(604), 30);
    });
  });

  group('MushafCubit prefetch, bookmark, and restart persistence', () {
    test('prefetches ±2 pages, persists last page, and saves/restores bookmark JSON',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final repo = _TrackingFakeQuranRepo();

      final cubit = MushafCubit(
        quranRepository: repo,
        prefsService: prefs,
      );
      await cubit.init(initialPage: 10);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(cubit.state.currentPage, 10);
      expect(prefs.getMushafLastPage(), 10);
      expect(repo.requestedPages, containsAll([8, 9, 10, 11, 12]));
      expect(cubit.state.pages.keys, containsAll([8, 9, 10, 11, 12]));

      // Select ayah on page 10 and save reading bookmark.
      final ayah = cubit.state.pageData(10)!.ayahs.first;
      await cubit.selectAyah(ayah, pageNumber: 10);
      final msg = await cubit.saveBookmarkForSelected();
      expect(msg, contains('الآية ١'));

      final rawBm = jsonDecode(sp.getString(StorageKeys.bookmark)!)
          as Map<String, dynamic>;
      expect(rawBm, {
        'surah': 2,
        'ayah': 1,
        'page': 10,
        'source': 'mushaf',
      });

      // Turn to page 25 without saving a new bookmark.
      await cubit.onPageChanged(25);
      expect(prefs.getMushafLastPage(), 25);

      // Simulate cold restart with fresh cubit: restores last opened page 25.
      final restarted = MushafCubit(
        quranRepository: repo,
        prefsService: prefs,
      );
      await restarted.init();
      expect(restarted.state.currentPage, 25);

      // Go to saved bookmark jumps back to page 10 and selects ayah 1.
      final jumped = await restarted.goToBookmark();
      expect(jumped, isTrue);
      expect(restarted.state.currentPage, 10);
      expect(restarted.state.selectedAyah?.ayah, 1);
      expect(restarted.state.selectedAyah?.page, 10);

      await cubit.close();
      await restarted.close();
    });

    test('visited pages open offline permanently from HiveCacheStore', () async {
      final tempDir =
          await Directory.systemTemp.createTemp('ward_mushaf_offline_');
      final cacheStore =
          await HiveCacheStore.init(directoryPath: tempDir.path);
      final adapter = _OfflineToggleAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.alquran.cloud/v1'))
        ..httpClientAdapter = adapter;
      final repo = QuranRepositoryImpl(
        dioClient: DioClient(dio: dio),
        cacheStore: cacheStore,
        enableBackgroundRefresh: false,
      );

      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);

      final cubit1 = MushafCubit(quranRepository: repo, prefsService: prefs);
      await cubit1.init(initialPage: 5);
      expect(cubit1.state.pageData(5)?.ayahs.first.text, 'آية صفحة 5');
      await cubit1.close();

      // Switch adapter offline and start fresh cubit.
      adapter.offline = true;
      final cubit2 = MushafCubit(quranRepository: repo, prefsService: prefs);
      await cubit2.init(initialPage: 5);
      expect(cubit2.state.pageData(5)?.ayahs.first.text, 'آية صفحة 5');
      expect(cubit2.state.errorForPage(5), isNull);
      await cubit2.close();

      await Hive.close();
      await tempDir.delete(recursive: true);
    });

    test('Mushaf font size persists across restarts via SettingsCubit',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();

      final c1 = SettingsCubit(SharedPrefsSettingsRepository(sp));
      expect(c1.state.mushafFontSize, 27);
      await c1.setMushafFontSize(34);
      expect(sp.getDouble(StorageKeys.mushafFont), 34);
      await c1.close();

      final c2 = SettingsCubit(SharedPrefsSettingsRepository(sp));
      expect(c2.state.mushafFontSize, 34);
      await c2.close();
    });
  });

  group('Mushaf responsive matrix & RTL swipe tests', () {
    testWidgets('MushafScreen passes full responsive matrix', (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.mushaf,
      );
    });

    testWidgets(
        'MushafScreen with selected ayah action bar passes responsive matrix',
        (tester) async {
      await expectRouteCleanAcrossMatrix(
        tester,
        initialRoute: AppRoutes.mushafLocation(page: 1, surah: 1, ayah: 1),
      );
    });

    testWidgets('RTL PageView swipe advances 1 -> 2 and jump sheet navigates',
        (tester) async {
      await registerTestServiceLocator(
        initialPrefs: {StorageKeys.theme: 'light'},
      );
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final router = AppRouter.createRouter(initialLocation: AppRoutes.mushaf);
      await tester.pumpWidget(WardApp(router: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.textContaining('صفحة ١ / ٦٠٤'), findsOneWidget);

      // In RTL, swiping finger left-to-right turns to next page (page 2).
      await tester.fling(
        find.byType(PageView),
        const Offset(300, 0),
        800,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('صفحة ٢ / ٦٠٤'), findsOneWidget);

      // Tap page chip to open MushafIndexSheet and switch to الجزء tab.
      await tester.tap(find.textContaining('صفحة ٢ / ٦٠٤'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(AppStrings.mushafIndexTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.mushafTabJuz));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Jump to Juz 2 (starts on page 22).
      await tester.tap(find.text('الجزء ٢'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('صفحة ٢٢ / ٦٠٤'), findsOneWidget);
    });
  });
}
