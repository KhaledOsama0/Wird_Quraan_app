import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/prayer/data/repositories/prayer_repository_impl.dart';
import '../../features/prayer/domain/repositories/prayer_repository.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/data/repositories/tafsir_repository_impl.dart';
import '../../features/quran/data/repositories/timings_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/domain/repositories/tafsir_repository.dart';
import '../../features/quran/domain/repositories/timings_repository.dart';
import '../../features/quran/presentation/cubit/saved_ayahs_cubit.dart';
import '../../features/quran/presentation/cubit/surah_index_cubit.dart';
import '../../features/settings/data/shared_prefs_settings_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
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

  // TODO(task-5): Register audio service / reciter playback controller.
  // TODO(task-6): Register notification and location services.
}
