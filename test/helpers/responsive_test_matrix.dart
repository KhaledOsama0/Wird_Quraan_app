import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran/app.dart';
import 'package:quran/core/data/static_data_loader.dart';
import 'package:quran/core/di/service_locator.dart';
import 'package:quran/core/network/dio_client.dart';
import 'package:quran/core/router/app_router.dart';
import 'package:quran/core/storage/prefs_service.dart';
import 'package:quran/core/theme/ward_theme.dart';
import 'package:quran/core/utils/result.dart';
import 'package:quran/features/audio/data/audio_downloads_repository.dart';
import 'package:quran/features/audio/domain/audio_focus_coordinator.dart';
import 'package:quran/features/audio/domain/ward_audio_engine.dart';
import 'package:quran/features/audio/presentation/cubit/audio_cubit.dart';
import 'package:quran/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:quran/features/duas/presentation/cubit/duas_cubit.dart';
import 'package:quran/features/home/presentation/cubit/home_cubit.dart';
import 'package:quran/features/khatma/presentation/cubit/khatma_cubit.dart';
import 'package:quran/features/podcasts/domain/models/radio_station.dart';
import 'package:quran/features/podcasts/domain/repositories/radio_repository.dart';
import 'package:quran/features/podcasts/presentation/cubit/podcasts_radio_cubit.dart';
import 'package:quran/features/seerah/presentation/cubit/seerah_cubit.dart';
import 'package:quran/features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import 'package:quran/features/prayer/data/local/adhan_local_calculator.dart';
import 'package:quran/features/prayer/data/services/adhan_preview_player.dart';
import 'package:quran/features/prayer/data/services/geolocator_prayer_location_service.dart';
import 'package:quran/features/prayer/data/services/prayer_device_service.dart';
import 'package:quran/features/prayer/domain/models/prayer_day.dart';
import 'package:quran/features/prayer/domain/repositories/prayer_repository.dart';
import 'package:quran/features/prayer/domain/services/prayer_notification_service.dart';
import 'package:quran/features/prayer/presentation/cubit/prayer_cubit.dart';
import 'package:quran/features/quran/domain/models/ayah.dart';
import 'package:quran/features/quran/domain/models/ayah_timing.dart';
import 'package:quran/features/quran/domain/models/mushaf_page.dart';
import 'package:quran/features/quran/domain/models/surah.dart';
import 'package:quran/features/quran/domain/repositories/quran_repository.dart';
import 'package:quran/features/quran/domain/repositories/tafsir_repository.dart';
import 'package:quran/features/quran/domain/repositories/timings_repository.dart';
import 'package:quran/features/quran/presentation/cubit/saved_ayahs_cubit.dart';
import 'package:quran/features/quran/presentation/cubit/surah_index_cubit.dart';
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

class TestFakeQuranRepository implements QuranRepository {
  static final List<Surah> sampleSurahs = List.generate(
    114,
    (i) => Surah(
      number: i + 1,
      name: i == 0
          ? 'سُورَةُ ٱلْفَاتِحَةِ'
          : (i == 1 ? 'سُورَةُ البَقَرَةِ' : 'سورة ${i + 1}'),
      englishName: i == 0 ? 'Al-Faatiha' : 'Surah ${i + 1}',
      englishNameTranslation: 'Surah ${i + 1}',
      numberOfAyahs: i == 1 ? 286 : 7,
      revelationType: i == 1 ? 'Medinan' : 'Meccan',
    ),
  );

  @override
  Future<Result<List<Surah>>> getSurahList() async => Success(sampleSurahs);

  @override
  Future<Result<SurahDetail>> getSurah(
    int surahNumber, {
    String? edition,
  }) async {
    final surah = sampleSurahs[(surahNumber - 1).clamp(0, 113)];
    return Success(
      SurahDetail(
        surah: surah,
        editionIdentifier: edition,
        ayahs: List.generate(
          surah.numberOfAyahs.clamp(1, 12),
          (i) => Ayah(
            number: i + 1,
            numberInSurah: i + 1,
            text: edition != null
                ? 'Translation of ayah ${i + 1}'
                : 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ آية تجريبية ${i + 1}',
            juz: 1,
            page: 1,
          ),
        ),
      ),
    );
  }

  @override
  Future<Result<MushafPage>> getMushafPage(int pageNumber) async => Success(
        MushafPage(
          pageNumber: pageNumber,
          ayahs: const [
            Ayah(
              number: 1,
              numberInSurah: 1,
              text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
              juz: 1,
              page: 1,
              surahNumber: 1,
              surahName: 'سُورَةُ ٱلْفَاتِحَةِ',
            ),
          ],
        ),
      );

  @override
  Future<Result<List<QuranSearchMatch>>> searchQuran(String query) async =>
      const Success([
        QuranSearchMatch(
          number: 153,
          numberInSurah: 153,
          text: 'يَا أَيُّهَا الَّذِينَ آمَنُوا اسْتَعِينُوا بِالصَّبْرِ وَالصَّلَاةِ',
          surahNumber: 2,
          surahName: 'سُورَةُ البَقَرَةِ',
        ),
      ]);
}

class TestFakeTafsirRepository implements TafsirRepository {
  @override
  Future<Result<TafsirEntry>> getAyahTafsir(
    int surahNumber,
    int ayahNumber,
  ) async =>
      Success(
        TafsirEntry(
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
          text: 'تفسير ميسر تجريبي للآية.',
        ),
      );
}

class TestFakeTimingsRepository implements TimingsRepository {
  @override
  Future<Result<List<TimingRead>>> getTimingReads() async => const Success([
        TimingRead(
          id: 1,
          name: 'مشاري العفاسي',
          folderUrl: 'https://server8.mp3quran.net/afs/',
        ),
        TimingRead(
          id: 2,
          name: 'ماهر المعيقلي',
          folderUrl: 'https://server12.mp3quran.net/maher/',
        ),
      ]);

  @override
  Future<Result<SurahTimings?>> getSurahTimings(
    String reciterId,
    int surahNumber,
  ) async {
    if (reciterId == 'sudais') return const Success(null);
    return Success(
      SurahTimings(
        readId: reciterId == 'maher' ? 2 : 1,
        surahNumber: surahNumber,
        reciterId: reciterId,
        rows: const [
          AyahTiming(ayah: 1, startSeconds: 0.0, endSeconds: 5.0),
          AyahTiming(ayah: 2, startSeconds: 5.0, endSeconds: 10.0),
          AyahTiming(ayah: 3, startSeconds: 10.0, endSeconds: 16.0),
        ],
      ),
    );
  }
}

class TestFakeAudioEngine implements WardAudioEngine {
  final StreamController<AudioEngineSnapshot> _controller =
      StreamController<AudioEngineSnapshot>.broadcast();
  AudioEngineSnapshot _snapshot = const AudioEngineSnapshot();
  final List<String> loadedUrls = [];
  final List<bool> loadedLocalFlags = [];
  final List<String> loadedTitles = [];
  final List<String> loadedArtists = [];
  final List<String> loadedChannels = [];
  final List<bool> loadedLiveFlags = [];
  final List<Duration> soughtPositions = [];
  Future<void> Function()? onSkipToNextCb;
  Future<void> Function()? onSkipToPreviousCb;
  Future<void> Function()? onCompletedCb;

  @override
  Stream<AudioEngineSnapshot> get snapshotStream => _controller.stream;

  @override
  AudioEngineSnapshot get currentSnapshot => _snapshot;

  void pushSnapshot(AudioEngineSnapshot next) {
    _snapshot = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  Future<void> triggerCompleted() async {
    await onCompletedCb?.call();
  }

  @override
  void setCallbacks({
    Future<void> Function()? onSkipToNext,
    Future<void> Function()? onSkipToPrevious,
    Future<void> Function()? onCompleted,
  }) {
    onSkipToNextCb = onSkipToNext;
    onSkipToPreviousCb = onSkipToPrevious;
    onCompletedCb = onCompleted;
  }

  @override
  Future<void> setMediaSource({
    required String sourceId,
    required String title,
    required String artist,
    required String urlOrPath,
    required bool isLocalFile,
    Duration initialPosition = Duration.zero,
    bool autoplay = false,
    String focusChannel = 'quran',
    bool isLiveStream = false,
  }) async {
    loadedUrls.add(urlOrPath);
    loadedLocalFlags.add(isLocalFile);
    loadedTitles.add(title);
    loadedArtists.add(artist);
    loadedChannels.add(focusChannel);
    loadedLiveFlags.add(isLiveStream);
    pushSnapshot(
      _snapshot.copyWith(
        sourceId: sourceId,
        position: isLiveStream ? Duration.zero : initialPosition,
        status: AudioEngineStatus.ready,
        playing: autoplay,
        duration: isLiveStream ? null : const Duration(seconds: 60),
        clearDuration: isLiveStream,
      ),
    );
  }

  @override
  Future<void> updateMetadata({
    String? title,
    String? artist,
    Duration? duration,
  }) async {}

  @override
  Future<void> play() async {
    pushSnapshot(
      _snapshot.copyWith(playing: true, status: AudioEngineStatus.ready),
    );
  }

  @override
  Future<void> pause() async {
    pushSnapshot(_snapshot.copyWith(playing: false));
  }

  @override
  Future<void> stop() async {
    pushSnapshot(
      _snapshot.copyWith(
        playing: false,
        status: AudioEngineStatus.idle,
        position: Duration.zero,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    soughtPositions.add(position);
    pushSnapshot(_snapshot.copyWith(position: position));
  }

  @override
  Future<void> setSpeed(double speed) async {
    pushSnapshot(_snapshot.copyWith(speed: speed));
  }

  @override
  Future<void> setVolume(double volume) async {
    pushSnapshot(_snapshot.copyWith(volume: volume));
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

/// Registers lightweight fake repositories and cubits in [getIt] for widget tests.
Future<PrefsService> registerTestServiceLocator({
  Map<String, Object> initialPrefs = const {},
  StaticDataLoader? staticDataLoader,
}) async {
  await getIt.reset();
  SharedPreferences.setMockInitialValues(initialPrefs);
  final prefs = await SharedPreferences.getInstance();
  final prefsService = PrefsService(prefs);

  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerSingleton<PrefsService>(prefsService);
  getIt.registerSingleton<QuranRepository>(TestFakeQuranRepository());
  getIt.registerSingleton<TafsirRepository>(TestFakeTafsirRepository());
  getIt.registerSingleton<TimingsRepository>(TestFakeTimingsRepository());
  getIt.registerSingleton<AudioFocusCoordinator>(AudioFocusCoordinator());
  getIt.registerSingleton<AudioDownloadsRepository>(
    AudioDownloadsRepository(
      dioClient: DioClient(dio: Dio()),
      rootDirectoryProvider: () async =>
          '${Directory.systemTemp.path}/ward_widget_test_audio',
    ),
  );
  getIt.registerSingleton<WardAudioEngine>(TestFakeAudioEngine());
  getIt.registerSingleton<SettingsCubit>(
    SettingsCubit(SharedPrefsSettingsRepository(prefs)),
  );
  getIt.registerSingleton<SurahIndexCubit>(
    SurahIndexCubit(
      quranRepository: getIt<QuranRepository>(),
      prefsService: prefsService,
    )..load(),
  );
  getIt.registerSingleton<SavedAyahsCubit>(
    SavedAyahsCubit(prefsService: prefsService),
  );
  getIt.registerSingleton<AudioCubit>(
    AudioCubit(
      engine: getIt<WardAudioEngine>(),
      timingsRepository: getIt<TimingsRepository>(),
      quranRepository: getIt<QuranRepository>(),
      downloadsRepository: getIt<AudioDownloadsRepository>(),
      prefsService: prefsService,
      focusCoordinator: getIt<AudioFocusCoordinator>(),
    ),
  );
  getIt.registerSingleton<PrayerRepository>(TestFakePrayerRepository());
  getIt.registerSingleton<PrayerNotificationService>(
    NoopPrayerNotificationService(),
  );
  getIt.registerSingleton<PrayerLocationService>(
    TestFakePrayerLocationService(),
  );
  getIt.registerSingleton<PrayerDeviceService>(TestFakePrayerDeviceService());
  getIt.registerSingleton<AdhanPreviewPlayer>(TestFakeAdhanPreviewPlayer());
  getIt.registerSingleton<PrayerCubit>(
    PrayerCubit(
      repository: getIt<PrayerRepository>(),
      prefsService: prefsService,
      notificationService: getIt<PrayerNotificationService>(),
      locationService: getIt<PrayerLocationService>(),
      deviceService: getIt<PrayerDeviceService>(),
      adhanPlayer: getIt<AdhanPreviewPlayer>(),
      startCountdownTimer: false,
    )..init(),
  );
  getIt.registerSingleton<StaticDataLoader>(
    staticDataLoader ?? StaticDataLoader(bundle: TestLocalAssetBundle()),
  );
  getIt.registerSingleton<AzkarCubit>(
    AzkarCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      prefsService: prefsService,
      observeLifecycle: false,
    )..init(),
  );
  getIt.registerFactory<DuasCubit>(
    () => DuasCubit(staticDataLoader: getIt<StaticDataLoader>())..init(),
  );
  getIt.registerSingleton<TasbeehCubit>(
    TasbeehCubit(prefsService: prefsService),
  );
  getIt.registerSingleton<KhatmaCubit>(
    KhatmaCubit(prefsService: prefsService),
  );
  getIt.registerSingleton<HomeCubit>(
    HomeCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      prefsService: prefsService,
    )..init(),
  );
  getIt.registerSingleton<RadioRepository>(TestFakeRadioRepository());
  getIt.registerSingleton<SeerahCubit>(
    SeerahCubit(staticDataLoader: getIt<StaticDataLoader>()),
  );
  getIt.registerSingleton<PodcastsRadioCubit>(
    PodcastsRadioCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      radioRepository: getIt<RadioRepository>(),
      engine: getIt<WardAudioEngine>(),
      focusCoordinator: getIt<AudioFocusCoordinator>(),
    ),
  );
  return prefsService;
}

class TestLocalAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final file = File(key);
    if (file.existsSync()) {
      return ByteData.sublistView(file.readAsBytesSync());
    }
    return rootBundle.load(key);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final file = File(key);
    if (file.existsSync()) {
      return file.readAsStringSync();
    }
    return super.loadString(key, cache: cache);
  }
}

class TestFakeRadioRepository implements RadioRepository {
  bool shouldFail = false;

  static const List<RadioStation> sampleStations = [
    RadioStation(
      id: 21114,
      name: 'في ظلال السيرة النبوية',
      url: 'https://backup.qurango.net/radio/fi_zilal_alsiyra',
    ),
    RadioStation(
      id: 1,
      name: 'إذاعة القرآن الكريم - مكة',
      url: 'https://backup.qurango.net/radio/tarateel',
    ),
    RadioStation(
      id: 2,
      name: 'إذاعة مشاري العفاسي',
      url: 'https://backup.qurango.net/radio/mishary_alafasi',
    ),
  ];

  @override
  Future<Result<List<RadioStation>>> getRadios({
    bool forceRefresh = false,
  }) async {
    if (shouldFail) {
      return const Failure<List<RadioStation>>(
        'تعذر تحميل الإذاعات المباشرة حاليًا؛ يمكنك متابعة البودكاست أدناه.',
        isOffline: true,
      );
    }
    return const Success(sampleStations);
  }
}

class TestFakePrayerRepository implements PrayerRepository {
  @override
  Future<Result<PrayerDay>> getTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    DateTime? date,
  }) async {
    final preset = PrayerCityPreset.findMatch(city, country) ??
        PrayerCityPreset.presets.first;
    return Success(
      AdhanLocalCalculator.computeDay(
        latitude: preset.latitude,
        longitude: preset.longitude,
        date: date ?? DateTime(2026, 4, 15),
        method: method,
        school: school,
      ),
    );
  }

  @override
  Future<Result<PrayerDay>> getTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    DateTime? date,
  }) async {
    return Success(
      AdhanLocalCalculator.computeDay(
        latitude: latitude,
        longitude: longitude,
        date: date ?? DateTime(2026, 4, 15),
        method: method,
        school: school,
      ),
    );
  }

  @override
  Future<Result<List<PrayerDay>>> getMonthTimingsByCity({
    required String city,
    required String country,
    required int method,
    int school = 0,
    required int year,
    required int month,
  }) async =>
      Success([
        for (var d = 1; d <= 28; d++)
          AdhanLocalCalculator.computeDay(
            latitude: 31.0409,
            longitude: 31.3785,
            date: DateTime(year, month, d),
            method: method,
            school: school,
          ),
      ]);

  @override
  Future<Result<List<PrayerDay>>> getMonthTimingsByCoords({
    required double latitude,
    required double longitude,
    required int method,
    int school = 0,
    required int year,
    required int month,
  }) async =>
      Success([
        for (var d = 1; d <= 28; d++)
          AdhanLocalCalculator.computeDay(
            latitude: latitude,
            longitude: longitude,
            date: DateTime(year, month, d),
            method: method,
            school: school,
          ),
      ]);

  @override
  Future<Result<QiblaDirection>> getQibla({
    required double latitude,
    required double longitude,
  }) async =>
      Success(
        AdhanLocalCalculator.computeQibla(
          latitude: latitude,
          longitude: longitude,
        ),
      );
}

class TestFakePrayerLocationService implements PrayerLocationService {
  int requestCount = 0;

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}

  @override
  Future<LocationLookupResult> requestCurrentPosition() async {
    requestCount++;
    return const LocationLookupResult(
      status: LocationLookupStatus.success,
      latitude: 30.0444,
      longitude: 31.2357,
    );
  }
}

class TestFakePrayerDeviceService implements PrayerDeviceService {
  @override
  Future<DeviceBatteryStatus> getBatteryStatus() async =>
      const DeviceBatteryStatus(
        sdkInt: 34,
        manufacturer: 'Google',
        brand: 'google',
        isIgnoringBatteryOptimizations: false,
      );

  @override
  Future<bool> openBatteryOptimizationSettings() async => true;
}

class TestFakeAdhanPreviewPlayer implements AdhanPreviewPlayer {
  final StreamController<bool> _ctrl = StreamController<bool>.broadcast();
  bool _playing = false;

  @override
  bool get isPlaying => _playing;

  @override
  Stream<bool> get playingStream => _ctrl.stream;

  @override
  Future<void> playVoice(String voiceId) async {
    _playing = true;
    _ctrl.add(true);
  }

  @override
  Future<void> stop() async {
    _playing = false;
    _ctrl.add(false);
  }

  @override
  Future<void> dispose() async {
    await _ctrl.close();
  }
}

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
  Future<void> Function(PrefsService prefs)? seedPrefs,
}) async {
  final prefs = await registerTestServiceLocator();
  if (seedPrefs != null) {
    await seedPrefs(prefs);
    getIt<SavedAyahsCubit>().reload();
    getIt<SurahIndexCubit>().refreshPrefs();
    getIt<KhatmaCubit>().reload();
    getIt<HomeCubit>().refreshReadingState();
  }

  await expectNoOverflowAcrossMatrix(
    tester,
    buildWidget: (themeMode) {
      getIt<SettingsCubit>().setThemeMode(themeMode);
      final router = AppRouter.createRouter(initialLocation: initialRoute);
      return WardApp(router: router);
    },
  );
}

/// Helper to wrap a standalone widget inside Ward's RTL Arabic theme for matrix testing.
Widget wrapWithWardTheme({
  required Widget child,
  required ThemeMode themeMode,
  SettingsCubit? settingsCubit,
  SurahIndexCubit? surahIndexCubit,
  SavedAyahsCubit? savedAyahsCubit,
  AudioCubit? audioCubit,
  PrayerCubit? prayerCubit,
  AzkarCubit? azkarCubit,
  TasbeehCubit? tasbeehCubit,
  KhatmaCubit? khatmaCubit,
  HomeCubit? homeCubit,
}) {
  final providers = <BlocProvider>[
    if (settingsCubit != null)
      BlocProvider<SettingsCubit>.value(value: settingsCubit)
    else if (getIt.isRegistered<SettingsCubit>())
      BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
    if (surahIndexCubit != null)
      BlocProvider<SurahIndexCubit>.value(value: surahIndexCubit)
    else if (getIt.isRegistered<SurahIndexCubit>())
      BlocProvider<SurahIndexCubit>.value(value: getIt<SurahIndexCubit>()),
    if (savedAyahsCubit != null)
      BlocProvider<SavedAyahsCubit>.value(value: savedAyahsCubit)
    else if (getIt.isRegistered<SavedAyahsCubit>())
      BlocProvider<SavedAyahsCubit>.value(value: getIt<SavedAyahsCubit>()),
    if (audioCubit != null)
      BlocProvider<AudioCubit>.value(value: audioCubit)
    else if (getIt.isRegistered<AudioCubit>())
      BlocProvider<AudioCubit>.value(value: getIt<AudioCubit>()),
    if (prayerCubit != null)
      BlocProvider<PrayerCubit>.value(value: prayerCubit)
    else if (getIt.isRegistered<PrayerCubit>())
      BlocProvider<PrayerCubit>.value(value: getIt<PrayerCubit>()),
    if (azkarCubit != null)
      BlocProvider<AzkarCubit>.value(value: azkarCubit)
    else if (getIt.isRegistered<AzkarCubit>())
      BlocProvider<AzkarCubit>.value(value: getIt<AzkarCubit>()),
    if (tasbeehCubit != null)
      BlocProvider<TasbeehCubit>.value(value: tasbeehCubit)
    else if (getIt.isRegistered<TasbeehCubit>())
      BlocProvider<TasbeehCubit>.value(value: getIt<TasbeehCubit>()),
    if (khatmaCubit != null)
      BlocProvider<KhatmaCubit>.value(value: khatmaCubit)
    else if (getIt.isRegistered<KhatmaCubit>())
      BlocProvider<KhatmaCubit>.value(value: getIt<KhatmaCubit>()),
    if (homeCubit != null)
      BlocProvider<HomeCubit>.value(value: homeCubit)
    else if (getIt.isRegistered<HomeCubit>())
      BlocProvider<HomeCubit>.value(value: getIt<HomeCubit>()),
  ];

  final app = MaterialApp(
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

  if (providers.isEmpty) return app;
  return MultiBlocProvider(providers: providers, child: app);
}
