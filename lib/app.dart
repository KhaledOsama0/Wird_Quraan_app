import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_strings.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/theme/ward_theme.dart';
import 'features/audio/presentation/cubit/audio_cubit.dart';
import 'features/azkar/presentation/cubit/azkar_cubit.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/khatma/presentation/cubit/khatma_cubit.dart';
import 'features/podcasts/presentation/cubit/podcasts_radio_cubit.dart';
import 'features/prayer/presentation/cubit/prayer_cubit.dart';
import 'features/quran/presentation/cubit/saved_ayahs_cubit.dart';
import 'features/quran/presentation/cubit/surah_index_cubit.dart';
import 'features/seerah/presentation/cubit/seerah_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/settings_state.dart';
import 'features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';

class WardApp extends StatefulWidget {
  const WardApp({
    super.key,
    this.router,
    this.settingsCubit,
    this.surahIndexCubit,
    this.savedAyahsCubit,
    this.audioCubit,
    this.prayerCubit,
    this.azkarCubit,
    this.tasbeehCubit,
    this.khatmaCubit,
    this.homeCubit,
    this.seerahCubit,
    this.podcastsRadioCubit,
  });

  final GoRouter? router;
  final SettingsCubit? settingsCubit;
  final SurahIndexCubit? surahIndexCubit;
  final SavedAyahsCubit? savedAyahsCubit;
  final AudioCubit? audioCubit;
  final PrayerCubit? prayerCubit;
  final AzkarCubit? azkarCubit;
  final TasbeehCubit? tasbeehCubit;
  final KhatmaCubit? khatmaCubit;
  final HomeCubit? homeCubit;
  final SeerahCubit? seerahCubit;
  final PodcastsRadioCubit? podcastsRadioCubit;

  @override
  State<WardApp> createState() => _WardAppState();
}

class _WardAppState extends State<WardApp> {
  late final GoRouter _router = widget.router ?? AppRouter.createRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsCubit = widget.settingsCubit ?? getIt<SettingsCubit>();
    final surahIndexCubit =
        widget.surahIndexCubit ?? getIt<SurahIndexCubit>();
    final savedAyahsCubit =
        widget.savedAyahsCubit ?? getIt<SavedAyahsCubit>();
    final audioCubit = widget.audioCubit ?? getIt<AudioCubit>();
    final prayerCubit = widget.prayerCubit ?? getIt<PrayerCubit>();
    final azkarCubit = widget.azkarCubit ?? getIt<AzkarCubit>();
    final tasbeehCubit = widget.tasbeehCubit ?? getIt<TasbeehCubit>();
    final khatmaCubit = widget.khatmaCubit ?? getIt<KhatmaCubit>();
    final homeCubit = widget.homeCubit ?? getIt<HomeCubit>();
    final seerahCubit = widget.seerahCubit ?? getIt<SeerahCubit>();
    final podcastsRadioCubit =
        widget.podcastsRadioCubit ?? getIt<PodcastsRadioCubit>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
        BlocProvider<SurahIndexCubit>.value(value: surahIndexCubit),
        BlocProvider<SavedAyahsCubit>.value(value: savedAyahsCubit),
        BlocProvider<AudioCubit>.value(value: audioCubit),
        BlocProvider<PrayerCubit>.value(value: prayerCubit),
        BlocProvider<AzkarCubit>.value(value: azkarCubit),
        BlocProvider<TasbeehCubit>.value(value: tasbeehCubit),
        BlocProvider<KhatmaCubit>.value(value: khatmaCubit),
        BlocProvider<HomeCubit>.value(value: homeCubit),
        BlocProvider<SeerahCubit>.value(value: seerahCubit),
        BlocProvider<PodcastsRadioCubit>.value(value: podcastsRadioCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          final platformBrightness = MediaQuery.platformBrightnessOf(context);
          final resolvedBrightness = switch (settingsState.themeMode) {
            ThemeMode.light => Brightness.light,
            ThemeMode.dark => Brightness.dark,
            ThemeMode.system => platformBrightness,
          };

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: WardTheme.systemOverlayStyleFor(resolvedBrightness),
            child: MaterialApp.router(
              title: AppStrings.appName,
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
              themeMode: settingsState.themeMode,
              routerConfig: _router,
              builder: (context, child) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: child ?? const SizedBox.shrink(),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
