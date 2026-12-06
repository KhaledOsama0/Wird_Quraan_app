import 'package:audio_service/audio_service.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/audio/data/audio_downloads_repository.dart';
import '../../features/audio/data/ward_audio_handler.dart';
import '../../features/audio/domain/audio_focus_coordinator.dart';
import '../../features/audio/domain/ward_audio_engine.dart';
import '../../features/audio/presentation/cubit/audio_cubit.dart';
import '../../features/azkar/presentation/cubit/azkar_cubit.dart';
import '../../features/duas/presentation/cubit/duas_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/khatma/presentation/cubit/khatma_cubit.dart';
import '../../features/podcasts/data/repositories/radio_repository_impl.dart';
import '../../features/podcasts/domain/repositories/radio_repository.dart';
import '../../features/podcasts/presentation/cubit/podcasts_radio_cubit.dart';
import '../../features/prayer/data/repositories/prayer_repository_impl.dart';
import '../../features/prayer/data/services/adhan_preview_player.dart';
import '../../features/prayer/data/services/flutter_prayer_notification_service.dart';
import '../../features/prayer/data/services/geolocator_prayer_location_service.dart';
import '../../features/prayer/data/services/prayer_device_service.dart';
import '../../features/prayer/domain/repositories/prayer_repository.dart';
import '../../features/prayer/domain/services/prayer_notification_service.dart';
import '../../features/prayer/presentation/cubit/prayer_cubit.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/data/repositories/tafsir_repository_impl.dart';
import '../../features/quran/data/repositories/timings_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/domain/repositories/tafsir_repository.dart';
import '../../features/quran/domain/repositories/timings_repository.dart';
import '../../features/quran/presentation/cubit/saved_ayahs_cubit.dart';
import '../../features/quran/presentation/cubit/surah_index_cubit.dart';
import '../../features/seerah/presentation/cubit/seerah_cubit.dart';
import '../../features/settings/data/shared_prefs_settings_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import '../data/static_data_loader.dart';
import '../network/dio_client.dart';
import '../storage/cache_store.dart';
import '../storage/prefs_service.dart';

final GetIt getIt = GetIt.instance;

/// Single composition root for registering Ward services, repositories, and cubits.
Future<void> setupServiceLocator({
  String? cacheDirectoryPath,
}) async {
  if (getIt.isRegistered<SharedPreferences>()) return;

  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerSingleton<PrefsService>(PrefsService(prefs));

  final cacheStore = await HiveCacheStore.init(
    directoryPath: cacheDirectoryPath,
  );
  getIt.registerSingleton<CacheStore>(cacheStore);
  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerLazySingleton<StaticDataLoader>(() => StaticDataLoader());

  getIt.registerLazySingleton<QuranRepository>(
    () => QuranRepositoryImpl(
      dioClient: getIt<DioClient>(),
      cacheStore: getIt<CacheStore>(),
    ),
  );
  getIt.registerLazySingleton<TafsirRepository>(
    () => TafsirRepositoryImpl(
      dioClient: getIt<DioClient>(),
      cacheStore: getIt<CacheStore>(),
    ),
  );
  getIt.registerLazySingleton<TimingsRepository>(
    () => TimingsRepositoryImpl(
      dioClient: getIt<DioClient>(),
      cacheStore: getIt<CacheStore>(),
    ),
  );
  getIt.registerLazySingleton<PrayerRepository>(
    () => PrayerRepositoryImpl(
      dioClient: getIt<DioClient>(),
      cacheStore: getIt<CacheStore>(),
    ),
  );

  getIt.registerLazySingleton<SettingsRepository>(
    () => SharedPrefsSettingsRepository(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(getIt<SettingsRepository>()),
  );

  getIt.registerLazySingleton<SurahIndexCubit>(
    () => SurahIndexCubit(
      quranRepository: getIt<QuranRepository>(),
      prefsService: getIt<PrefsService>(),
    )..load(),
  );
  getIt.registerLazySingleton<SavedAyahsCubit>(
    () => SavedAyahsCubit(prefsService: getIt<PrefsService>()),
  );

  // Audio player, focus coordinator & offline downloads (Task 5)
  final focusCoordinator = AudioFocusCoordinator();
  getIt.registerSingleton<AudioFocusCoordinator>(focusCoordinator);

  final downloadsRepo = AudioDownloadsRepository(dioClient: getIt<DioClient>());
  getIt.registerSingleton<AudioDownloadsRepository>(downloadsRepo);

  WardAudioEngine audioEngine;
  try {
    audioEngine = await AudioService.init<WardAudioHandler>(
      builder: () => WardAudioHandler(focusCoordinator: focusCoordinator),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.example.quran.channel.audio',
        androidNotificationChannelName: 'تلاوة القرآن والصوتيات',
        androidNotificationIcon: 'mipmap/launcher_icon',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  } catch (_) {
    // Fallback if platform channel isn't mounted (e.g. headless initialization).
    audioEngine = WardAudioHandler(focusCoordinator: focusCoordinator);
  }
  getIt.registerSingleton<WardAudioEngine>(audioEngine);

  getIt.registerLazySingleton<AudioCubit>(
    () => AudioCubit(
      engine: getIt<WardAudioEngine>(),
      timingsRepository: getIt<TimingsRepository>(),
      quranRepository: getIt<QuranRepository>(),
      downloadsRepository: getIt<AudioDownloadsRepository>(),
      prefsService: getIt<PrefsService>(),
      focusCoordinator: getIt<AudioFocusCoordinator>(),
    )..init(),
  );

  // Prayer times, Qibla, adhan preview & 7-day local notifications (Task 6)
  getIt.registerSingleton<PrayerNotificationService>(
    FlutterPrayerNotificationService(),
  );
  getIt.registerLazySingleton<PrayerLocationService>(
    () => GeolocatorPrayerLocationService(),
  );
  getIt.registerLazySingleton<PrayerDeviceService>(
    () => MethodChannelPrayerDeviceService(),
  );
  getIt.registerSingleton<AdhanPreviewPlayer>(
    JustAudioAdhanPlayer(focusCoordinator: focusCoordinator),
  );
  getIt.registerLazySingleton<PrayerCubit>(
    () => PrayerCubit(
      repository: getIt<PrayerRepository>(),
      prefsService: getIt<PrefsService>(),
      notificationService: getIt<PrayerNotificationService>(),
      locationService: getIt<PrayerLocationService>(),
      deviceService: getIt<PrayerDeviceService>(),
      adhanPlayer: getIt<AdhanPreviewPlayer>(),
    )..init(),
  );

  // Azkar, Duas & Tasbeeh (Task 7)
  getIt.registerLazySingleton<AzkarCubit>(
    () => AzkarCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      prefsService: getIt<PrefsService>(),
    )..init(),
  );
  getIt.registerFactory<DuasCubit>(
    () => DuasCubit(staticDataLoader: getIt<StaticDataLoader>())..init(),
  );
  getIt.registerLazySingleton<TasbeehCubit>(
    () => TasbeehCubit(prefsService: getIt<PrefsService>()),
  );

  // Home dashboard, Khatma & Stats (Task 8)
  getIt.registerLazySingleton<KhatmaCubit>(
    () => KhatmaCubit(prefsService: getIt<PrefsService>()),
  );
  getIt.registerLazySingleton<HomeCubit>(
    () => HomeCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      prefsService: getIt<PrefsService>(),
    )..init(),
  );

  // Seerah, Podcasts & Live Radios (Task 9)
  getIt.registerLazySingleton<RadioRepository>(
    () => RadioRepositoryImpl(
      dioClient: getIt<DioClient>(),
      cacheStore: getIt<CacheStore>(),
    ),
  );
  getIt.registerLazySingleton<SeerahCubit>(
    () => SeerahCubit(staticDataLoader: getIt<StaticDataLoader>()),
  );
  getIt.registerLazySingleton<PodcastsRadioCubit>(
    () => PodcastsRadioCubit(
      staticDataLoader: getIt<StaticDataLoader>(),
      radioRepository: getIt<RadioRepository>(),
      engine: getIt<WardAudioEngine>(),
      focusCoordinator: getIt<AudioFocusCoordinator>(),
    ),
  );
}
