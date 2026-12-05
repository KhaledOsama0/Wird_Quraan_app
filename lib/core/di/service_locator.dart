import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/data/shared_prefs_settings_repository.dart';
import '../../features/settings/domain/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Single composition root for registering Ward services, repositories, and cubits.
Future<void> setupServiceLocator() async {
  if (getIt.isRegistered<SharedPreferences>()) return;

  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  getIt.registerLazySingleton<SettingsRepository>(
    () => SharedPrefsSettingsRepository(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(getIt<SettingsRepository>()),
  );

  // TODO(task-2): Register Dio client, Hive CE boxes, and data repositories.
  // TODO(task-5): Register audio service / reciter playback controller.
  // TODO(task-6): Register prayer times, location, and notification services.
}
