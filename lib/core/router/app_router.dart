import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio/presentation/screens/downloads_screen.dart';
import '../../features/audio/presentation/widgets/floating_audio_bar.dart';
import '../../features/debug_data/presentation/debug_data_screen.dart';
import '../../features/design_gallery/presentation/design_gallery_screen.dart';
import '../../features/mushaf/presentation/screens/mushaf_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/quran/presentation/screens/quran_search_screen.dart';
import '../../features/quran/presentation/screens/quran_tab_screen.dart';
import '../../features/quran/presentation/screens/saved_ayahs_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shell/presentation/screens/more_screen.dart';
import '../../features/shell/presentation/screens/placeholder_feature_screen.dart';
import '../constants/app_strings.dart';
import '../di/service_locator.dart';
import '../responsive/adaptive_scaffold.dart';
import '../storage/prefs_service.dart';
import 'app_routes.dart';

/// Top-level adaptive router using [StatefulShellRoute.indexedStack].
abstract final class AppRouter {
  static const List<AdaptiveDestination> destinations = [
    AdaptiveDestination(
      label: AppStrings.navHome,
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      semanticsLabel: AppStrings.semNavHome,
    ),
    AdaptiveDestination(
      label: AppStrings.navQuran,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
      semanticsLabel: AppStrings.semNavQuran,
    ),
    AdaptiveDestination(
      label: AppStrings.navAzkar,
      icon: Icons.auto_awesome_outlined,
      selectedIcon: Icons.auto_awesome_rounded,
      semanticsLabel: AppStrings.semNavAzkar,
    ),
    AdaptiveDestination(
      label: AppStrings.navPrayer,
      icon: Icons.mosque_outlined,
      selectedIcon: Icons.mosque_rounded,
      semanticsLabel: AppStrings.semNavPrayer,
    ),
    AdaptiveDestination(
      label: AppStrings.navMore,
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
      semanticsLabel: AppStrings.semNavMore,
    ),
  ];

  static bool _shouldShowMiniPlayer(String path) {
    return path.startsWith(AppRoutes.quran) ||
        path == AppRoutes.mushaf ||
        path == AppRoutes.reading;
  }

  static GoRouter createRouter({String initialLocation = AppRoutes.home}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            final showMiniPlayer = _shouldShowMiniPlayer(state.uri.path);
            return AdaptiveScaffold(
              destinations: destinations,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              miniPlayer: showMiniPlayer ? const FloatingAudioBar() : null,
              body: navigationShell,
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  // TODO(task-8): Surface readingBookmark / lastRead resume hook
                  // linking directly to AppRoutes.mushafLocation(...) or quranReaderLocation(...).
                  builder: (context, state) => const PlaceholderFeatureScreen(
                    title: AppStrings.navHome,
                    subtitle: AppStrings.appTagline,
                    icon: Icons.home_rounded,
                    showBrandEmblem: true,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.quran,
                  builder: (context, state) => const QuranTabScreen(),
                  routes: [
                    GoRoute(
                      path: 'search',
                      builder: (context, state) => const QuranSearchScreen(),
                    ),
                    GoRoute(
                      path: 'reader/:surah',
                      builder: (context, state) {
                        final surah = int.tryParse(
                              state.pathParameters['surah'] ?? '',
                            ) ??
                            1;
                        final ayah = int.tryParse(
                          state.uri.queryParameters['ayah'] ?? '',
                        );
                        return QuranReaderScreen(
                          surahNumber: surah,
                          targetAyah: ayah,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.azkar,
                  builder: (context, state) => const PlaceholderFeatureScreen(
                    title: AppStrings.navAzkar,
                    subtitle: AppStrings.appHeroBadge,
                    icon: Icons.auto_awesome_rounded,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.prayer,
                  builder: (context, state) => const PlaceholderFeatureScreen(
                    title: AppStrings.navPrayer,
                    subtitle: AppStrings.appTagline,
                    icon: Icons.mosque_rounded,
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.more,
                  builder: (context, state) => const MoreScreen(),
                  routes: [
                    GoRoute(
                      path: 'mushaf',
                      builder: (context, state) {
                        final page = int.tryParse(
                          state.uri.queryParameters['page'] ?? '',
                        );
                        final surah = int.tryParse(
                          state.uri.queryParameters['surah'] ?? '',
                        );
                        final ayah = int.tryParse(
                          state.uri.queryParameters['ayah'] ?? '',
                        );
                        return MushafScreen(
                          initialPage: page,
                          focusSurah: surah,
                          focusAyah: ayah,
                        );
                      },
                    ),
                    GoRoute(
                      path: 'reading',
                      builder: (context, state) {
                        final lastRead = getIt.isRegistered<PrefsService>()
                            ? getIt<PrefsService>().getLastRead()
                            : null;
                        return QuranReaderScreen(
                          surahNumber: lastRead?.surah ?? 1,
                          targetAyah: lastRead?.ayah,
                        );
                      },
                    ),
                    GoRoute(
                      path: 'duas',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destDuas,
                        subtitle: AppStrings.destDuasDesc,
                        icon: Icons.volunteer_activism_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'seerah',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destSeerah,
                        subtitle: AppStrings.destSeerahDesc,
                        icon: Icons.history_edu_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'podcasts',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destPodcasts,
                        subtitle: AppStrings.destPodcastsDesc,
                        icon: Icons.podcasts_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'tasbeeh',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destTasbeeh,
                        subtitle: AppStrings.destTasbeehDesc,
                        icon: Icons.touch_app_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'khatma',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destKhatma,
                        subtitle: AppStrings.destKhatmaDesc,
                        icon: Icons.task_alt_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'stats',
                      builder: (context, state) =>
                          const PlaceholderFeatureScreen(
                        title: AppStrings.destStats,
                        subtitle: AppStrings.destStatsDesc,
                        icon: Icons.insights_rounded,
                      ),
                    ),
                    GoRoute(
                      path: 'saved',
                      builder: (context, state) => const SavedAyahsScreen(),
                    ),
                    GoRoute(
                      path: 'downloads',
                      builder: (context, state) => const DownloadsScreen(),
                    ),
                    GoRoute(
                      path: 'settings',
                      builder: (context, state) => const SettingsScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        if (kDebugMode)
          GoRoute(
            path: AppRoutes.designGallery,
            builder: (context, state) => const DesignGalleryScreen(),
          ),
        if (kDebugMode)
          GoRoute(
            path: AppRoutes.debugData,
            builder: (context, state) => const DebugDataScreen(),
          ),
      ],
    );
  }
}
