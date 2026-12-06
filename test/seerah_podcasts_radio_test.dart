import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/core/constants/app_strings.dart';
import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/router/app_routes.dart';
import 'package:quran/core/storage/cache_store.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/audio/data/audio_downloads_repository.dart';
import 'package:quran/features/audio/domain/audio_focus_coordinator.dart';
import 'package:quran/features/audio/domain/ward_audio_engine.dart';
import 'package:quran/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:quran/features/podcasts/data/repositories/radio_repository_impl.dart';
import 'package:quran/features/podcasts/domain/models/radio_station.dart';
import 'package:quran/features/podcasts/domain/repositories/radio_repository.dart';
import 'package:quran/features/podcasts/presentation/cubit/podcasts_radio_cubit.dart';
import 'package:quran/features/podcasts/presentation/cubit/podcasts_radio_state.dart';
import 'package:quran/features/podcasts/presentation/screens/podcasts_screen.dart';
import 'package:quran/features/seerah/presentation/cubit/seerah_cubit.dart';
import 'package:quran/features/seerah/presentation/screens/seerah_detail_screen.dart';
import 'package:quran/features/seerah/presentation/screens/seerah_screen.dart';
import 'package:quran/app.dart';

import 'helpers/responsive_test_matrix.dart';

class _InMemoryCacheStore implements CacheStore {
  final Map<String, String> _perm = {};
  final Map<String, CachedPayload> _ttl = {};

  @override
  Future<void> clearAll() async {
    _perm.clear();
    _ttl.clear();
  }

  @override
  Future<String?> getPermanent(String key) async => _perm[key];

  @override
  Future<CachedPayload?> getStale(String key) async => _ttl[key];

  @override
  Future<CachedPayload?> getWithTtl(String key, Duration ttl) async =>
      _ttl[key];

  @override
  Future<int> permanentEntryCount() async => _perm.length;

  @override
  Future<void> putPermanent(String key, String rawJson) async {
    _perm[key] = rawJson;
  }

  @override
  Future<void> putWithTtl(String key, String rawJson) async {
    _ttl[key] = CachedPayload(
      rawJson: rawJson,
      cachedAt: DateTime.now(),
      isExpired: false,
    );
  }

  @override
  Future<int> ttlEntryCount() async => _ttl.length;
}

class _MockRadiosHttpAdapter implements HttpClientAdapter {
  bool shouldFail = false;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (shouldFail) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Offline',
      );
    }
    final stations = [
      for (var i = 1; i <= 15; i++)
        {
          'id': 100 + i,
          'name': 'محطة عامة رقم $i',
          'url': 'https://example.com/radio/$i',
        },
      {
        'id': 201,
        'name': 'إذاعة السديس',
        'url': 'https://backup.qurango.net/radio/sudais',
      },
      {
        'id': 202,
        'name': 'إذاعة تفسير كتاب الله',
        'url': 'https://backup.qurango.net/radio/tafseer',
      },
      {
        'id': 203,
        'name': 'إذاعة في ظلال السيرة النبوية',
        'url': 'https://backup.qurango.net/radio/fi_zilal_alsiyra',
      },
      {
        'id': 204,
        'name': 'إذاعة القرآن الكريم',
        'url': 'https://backup.qurango.net/radio/tarateel',
      },
    ];
    return ResponseBody.fromString(
      jsonEncode({'radios': stations}),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Seerah logic & UI verification', () {
    test('loads all 10 Seerah events grouped by era and filters correctly',
        () async {
      final loader = StaticDataLoader();
      final cubit = SeerahCubit(staticDataLoader: loader);
      await cubit.init();

      expect(cubit.state.events.length, 10);
      expect(cubit.state.groupedEvents.length, 3);
      expect(cubit.state.groupedEvents[0].eraKey, 'makkah');
      expect(cubit.state.groupedEvents[0].events.length, 3);
      expect(cubit.state.groupedEvents[1].eraKey, 'madinah');
      expect(cubit.state.groupedEvents[1].events.length, 4);
      expect(cubit.state.groupedEvents[2].eraKey, 'conquests');
      expect(cubit.state.groupedEvents[2].events.length, 3);

      cubit.selectEra('conquests');
      expect(cubit.state.groupedEvents.length, 1);
      expect(cubit.state.selectedEvent?.era, 'conquests');

      cubit.selectEra('all');
      expect(cubit.state.orderedFilteredEvents.length, 10);
      expect(cubit.state.selectedEvent?.id, 'badr');

      cubit.selectEvent('birth');
      cubit.selectNext();
      expect(
        cubit.state.selectedEvent?.id,
        cubit.state.orderedFilteredEvents[1].id,
      );
      cubit.selectPrevious();
      expect(
        cubit.state.selectedEvent?.id,
        cubit.state.orderedFilteredEvents[0].id,
      );

      await cubit.close();
    });

    testWidgets(
        'compact Seerah timeline opens full event details with next/previous navigation',
        (tester) async {
      await registerTestServiceLocator();
      await tester.runAsync(() => getIt<StaticDataLoader>().loadSeerah());
      await getIt<SeerahCubit>().init();
      addTearDown(() async {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        await getIt.reset();
      });

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);

      final router = AppRouter.createRouter(initialLocation: AppRoutes.seerah);
      await tester.pumpWidget(WardApp(router: router));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('المولد المبارك والنشأة الطاهرة'), findsOneWidget);
      await tester.tap(find.text('المولد المبارك والنشأة الطاهرة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify full text + source + lessons on SeerahDetailScreen
      expect(
        find.textContaining('وُلد النبي محمد ﷺ في مكة يتيم الأب'),
        findsOneWidget,
      );
      expect(find.text(AppStrings.seerahSourceNote), findsOneWidget);

      // Navigate Next -> Revelation event
      await tester.ensureVisible(find.text(AppStrings.seerahNextEvent));
      await tester.tap(find.text(AppStrings.seerahNextEvent));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('نزول الوحي في غار حراء'), findsWidgets);

      // Navigate Previous -> back to Birth event
      await tester.ensureVisible(find.text(AppStrings.seerahPrevEvent));
      await tester.tap(find.text(AppStrings.seerahPrevEvent));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('المولد المبارك والنشأة الطاهرة'), findsWidgets);
    });
  });

  group('RadioRepositoryImpl priority sorting & offline error', () {
    test('sorts stations by priority keywords, caps at 12, and reports offline errors',
        () async {
      final adapter = _MockRadiosHttpAdapter();
      final dio = DioClient(
        dio: Dio()..httpClientAdapter = adapter,
        maxRetries: 0,
      );
      final cache = _InMemoryCacheStore();
      final repo = RadioRepositoryImpl(dioClient: dio, cacheStore: cache);

      final res = await repo.getRadios();
      expect(res, isA<Success<List<RadioStation>>>());
      final list = (res as Success<List<RadioStation>>).data;
      expect(list.length, 12);
      expect(list[0].name, contains('السيرة'));
      expect(list[1].name, contains('القرآن'));
      expect(list[2].name, contains('تفسير'));
      expect(list[3].name, contains('السديس'));

      // Explicit forceRefresh when offline returns Failure for Retry UI
      adapter.shouldFail = true;
      final failRes = await repo.getRadios(forceRefresh: true);
      expect(failRes, isA<Failure<List<RadioStation>>>());
      expect((failRes as Failure<List<RadioStation>>).isOffline, isTrue);
    });
  });

  group('Podcasts & Radio playback + two-way Quran mutual exclusion', () {
    test(
        'radio stops playing surah and surah stops playing radio via shared handler & focus',
        () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = PrefsService(sp);
      final engine = TestFakeAudioEngine();
      final coord = AudioFocusCoordinator();
      final tempDir = await Directory.systemTemp.createTemp('ward_radio_test_');
      addTearDown(() async {
        await engine.dispose();
        if (await tempDir.exists()) await tempDir.delete(recursive: true);
      });

      final downloads = AudioDownloadsRepository(
        dioClient: DioClient(dio: Dio()),
        rootDirectoryProvider: () async => tempDir.path,
      );
      final audioCubit = AudioCubit(
        engine: engine,
        timingsRepository: TestFakeTimingsRepository(),
        quranRepository: TestFakeQuranRepository(),
        downloadsRepository: downloads,
        prefsService: prefs,
        focusCoordinator: coord,
      );
      final radioRepo = TestFakeRadioRepository();
      final radioCubit = PodcastsRadioCubit(
        staticDataLoader: StaticDataLoader(),
        radioRepository: radioRepo,
        engine: engine,
        focusCoordinator: coord,
      );

      await audioCubit.init();
      await radioCubit.init();

      // 1. Start Surah playback first
      await audioCubit.togglePlayback();
      expect(audioCubit.state.playing, isTrue);
      expect(engine.lastIsLiveStreamForTest, isFalse);

      // 2. Select and play a Radio station -> stops Surah cleanly and loads live stream
      final station = TestFakeRadioRepository.sampleStations.first;
      await radioCubit.selectRadio(station);
      await Future<void>.delayed(Duration.zero);

      expect(radioCubit.state.isPlaying, isTrue);
      expect(radioCubit.state.selectedStation, station);
      expect(engine.loadedTitles.last, station.name);
      expect(engine.loadedArtists.last, AppStrings.radioLiveLabel);
      expect(engine.loadedChannels.last, 'podcast');
      expect(engine.loadedLiveFlags.last, isTrue);
      expect(audioCubit.state.playing, isFalse);

      // 3. Test lock-screen skipToNext advances station while Radio owns handler
      await engine.onSkipToNextCb?.call();
      await Future<void>.delayed(Duration.zero);
      expect(
        radioCubit.state.selectedStation,
        TestFakeRadioRepository.sampleStations[1],
      );
      expect(radioCubit.state.isPlaying, isTrue);

      // 4. Reverse: start Surah playback -> stops active Radio stream immediately
      await audioCubit.togglePlayback();
      await Future<void>.delayed(Duration.zero);

      expect(audioCubit.state.playing, isTrue);
      expect(engine.loadedChannels.last, 'quran');
      expect(engine.loadedLiveFlags.last, isFalse);
      expect(radioCubit.state.isPlaying, isFalse);
      expect(radioCubit.state.streamStatus, RadioStreamStatus.stopped);

      await audioCubit.close();
      await radioCubit.close();
      await downloads.dispose();
    });

    testWidgets(
        'podcasts links open external URLs and radio error shows Retry button',
        (tester) async {
      await registerTestServiceLocator();
      await tester.runAsync(() => getIt<StaticDataLoader>().loadPodcasts());
      await getIt<PodcastsRadioCubit>().init();
      addTearDown(() async {
        await getIt.reset();
      });
      final launchedUrls = <Uri>[];
      final cubit = getIt<PodcastsRadioCubit>();
      final fakeEngine = getIt<WardAudioEngine>() as TestFakeAudioEngine;
      final fakeRepo = getIt<RadioRepository>() as TestFakeRadioRepository;

      await tester.pumpWidget(
        wrapWithWardTheme(
          themeMode: ThemeMode.light,
          child: PodcastsScreen(
            cubit: cubit,
            urlLauncher: (uri) async {
              launchedUrls.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      // Verify Apple Podcasts & Simplecast RSS links exist and open via url_launcher
      expect(find.text('بودكاست فاهم'), findsOneWidget);
      await tester.ensureVisible(find.text('رابط RSS المباشر ↗'));
      await tester.tap(find.text('رابط RSS المباشر ↗'));
      await tester.pump();
      expect(
        launchedUrls.last.toString(),
        'https://feeds.simplecast.com/amv32V85',
      );

      await tester.ensureVisible(find.text('Apple Podcasts ↗').first);
      await tester.tap(find.text('Apple Podcasts ↗').first);
      await tester.pump();
      expect(
        launchedUrls.last.toString(),
        contains('podcasts.apple.com'),
      );

      // Simulate stream playback error -> verify inline Retry button recovers cleanly
      final station = TestFakeRadioRepository.sampleStations.first;
      await cubit.selectRadio(station);
      fakeEngine.pushSnapshot(
        fakeEngine.currentSnapshot.copyWith(
          playing: false,
          status: AudioEngineStatus.error,
          errorMessage: AppStrings.radioStreamError,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        cubit.state.streamStatus,
        RadioStreamStatus.error,
        reason: 'state=${cubit.state}, snap=${fakeEngine.currentSnapshot}',
      );
      expect(find.text(AppStrings.radioRetryBtn), findsOneWidget);

      await tester.ensureVisible(find.text(AppStrings.radioRetryBtn));
      await tester.tap(find.text(AppStrings.radioRetryBtn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(cubit.state.isPlaying, isTrue);

      // Simulate directory failure + recovery retry
      fakeRepo.shouldFail = true;
      await cubit.loadRadios(forceRefresh: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text(AppStrings.radioStationsError), findsOneWidget);

      fakeRepo.shouldFail = false;
      await tester.ensureVisible(find.text(AppStrings.radioRetryBtn));
      await tester.tap(find.text(AppStrings.radioRetryBtn));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(cubit.state.directoryStatus, RadioDirectoryStatus.loaded);
    });
  });

  group('Task 9 screens pass full 42-case responsive matrix', () {
    testWidgets('SeerahScreen passes full responsive matrix', (tester) async {
      await registerTestServiceLocator();
      await tester.runAsync(() => getIt<StaticDataLoader>().loadSeerah());
      await getIt<SeerahCubit>().init();
      addTearDown(() async => getIt.reset());
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: const SeerahScreen(),
        ),
      );
    });

    testWidgets('SeerahDetailScreen passes full responsive matrix',
        (tester) async {
      await registerTestServiceLocator();
      await tester.runAsync(() => getIt<StaticDataLoader>().loadSeerah());
      await getIt<SeerahCubit>().init();
      addTearDown(() async => getIt.reset());
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: const SeerahDetailScreen(eventId: 'revelation'),
        ),
      );
    });

    testWidgets('PodcastsScreen passes full responsive matrix', (tester) async {
      await registerTestServiceLocator();
      await tester.runAsync(() => getIt<StaticDataLoader>().loadPodcasts());
      await getIt<PodcastsRadioCubit>().init();
      addTearDown(() async => getIt.reset());
      await expectNoOverflowAcrossMatrix(
        tester,
        buildWidget: (themeMode) => wrapWithWardTheme(
          themeMode: themeMode,
          child: const PodcastsScreen(),
        ),
      );
    });
  });
}

extension on TestFakeAudioEngine {
  bool get lastIsLiveStreamForTest =>
      loadedLiveFlags.isNotEmpty && loadedLiveFlags.last;
}
