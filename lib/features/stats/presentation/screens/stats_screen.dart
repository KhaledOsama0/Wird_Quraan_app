import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../azkar/presentation/cubit/azkar_cubit.dart';
import '../../../azkar/presentation/cubit/azkar_state.dart';
import '../../../khatma/presentation/cubit/khatma_cubit.dart';
import '../../../khatma/presentation/cubit/khatma_state.dart';
import '../../../quran/presentation/cubit/saved_ayahs_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_state.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../../tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import '../../../tasbeeh/presentation/cubit/tasbeeh_state.dart';

/// Local achievement summary (`#stats`) matching `renderStats()` in `app.js`
/// plus live Azkar, Tasbeeh, Reading position, and 7-day Khatma weekly activity.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const List<String> _weekdayAr = [
    'ن',
    'ث',
    'ر',
    'خ',
    'ج',
    'س',
    'ح',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final prefs = getIt.isRegistered<PrefsService>() ? getIt<PrefsService>() : null;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.destStats),
      body: BlocBuilder<KhatmaCubit, KhatmaState>(
        builder: (context, khatma) {
          return BlocBuilder<AzkarCubit, AzkarState>(
            builder: (context, azkar) {
              return BlocBuilder<TasbeehCubit, TasbeehState>(
                builder: (context, tasbeeh) {
                  return BlocBuilder<SavedAyahsCubit, SavedAyahsState>(
                    builder: (context, savedState) {
                      return BlocBuilder<SurahIndexCubit, SurahIndexState>(
                        builder: (context, surahState) {
                          final favCount = surahState is SurahIndexLoaded
                              ? surahState.favorites.length
                              : (prefs?.getFavorites().length ?? 0);
                          final lastRead = surahState is SurahIndexLoaded
                              ? surahState.lastRead
                              : prefs?.getLastRead();
                          final bookmark = surahState is SurahIndexLoaded
                              ? surahState.bookmark
                              : prefs?.getBookmark();

                          final statTiles = [
                            (
                              value: arNum(savedState.ayahs.length),
                              label: AppStrings.statsSavedAyahsLabel,
                              icon: Icons.favorite_rounded,
                            ),
                            (
                              value: arNum(khatma.clampedPages),
                              label: AppStrings.statsKhatmaPagesLabel,
                              icon: Icons.auto_stories_rounded,
                            ),
                            (
                              value: arNum(favCount),
                              label: AppStrings.statsFavoriteSurahsLabel,
                              icon: Icons.bookmarks_rounded,
                            ),
                            (
                              value: '${arNum(khatma.days)} يومًا',
                              label: AppStrings.statsKhatmaDaysLabel,
                              icon: Icons.calendar_today_rounded,
                            ),
                            (
                              value:
                                  '${arNum(azkar.summary.totalCompletedItems)} / ${arNum(azkar.summary.totalItems)}',
                              label: AppStrings.statsAzkarDoneLabel,
                              icon: Icons.auto_awesome_rounded,
                            ),
                            (
                              value: arNum(tasbeeh.count),
                              label: AppStrings.statsTasbeehTotalLabel,
                              icon: Icons.touch_app_rounded,
                            ),
                          ];

                          return SingleChildScrollView(
                            padding: context.screen.pagePadding.add(
                              const EdgeInsetsDirectional.symmetric(
                                vertical: AppSpacing.lg,
                              ),
                            ),
                            child: MaxWidthContainer.dashboard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    AppStrings.statsHeroLabel,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: c.goldDeep,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    AppStrings.statsPageTitle,
                                    style: textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    AppStrings.statsPageSubtitle,
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),

                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final cols = constraints.maxWidth >= 720
                                          ? 3
                                          : (constraints.maxWidth >= 420
                                              ? 2
                                              : 1);
                                      final spacing = AppSpacing.sm;
                                      final width = (constraints.maxWidth -
                                              (spacing * (cols - 1))) /
                                          cols;
                                      return Wrap(
                                        spacing: spacing,
                                        runSpacing: spacing,
                                        children: [
                                          for (final tile in statTiles)
                                            SizedBox(
                                              width: width,
                                              child: _StatCard(
                                                value: tile.value,
                                                label: tile.label,
                                                icon: tile.icon,
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: AppSpacing.lg),

                                  if (lastRead != null || bookmark != null) ...[
                                    Container(
                                      padding:
                                          const EdgeInsets.all(AppSpacing.lg),
                                      decoration: BoxDecoration(
                                        color: c.paper,
                                        borderRadius: AppRadius.mediumAll,
                                        border: Border.all(color: c.line),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppStrings.statsReadingStatusTitle,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          if (bookmark != null)
                                            Text(
                                              'علامة المصحف: صفحة ${arNum(bookmark.page)} · سورة ${arNum(bookmark.surah)} الآية ${arNum(bookmark.ayah)}',
                                              style: textTheme.bodyMedium,
                                            ),
                                          if (lastRead != null)
                                            Text(
                                              'آخر قراءة في السور: سورة ${arNum(lastRead.surah)} · الآية ${arNum(lastRead.ayah)}',
                                              style: textTheme.bodySmall,
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                  ],

                                  // 7-day weekly reading activity chart
                                  _WeeklyKhatmaChart(
                                    history: khatma.weeklyHistory,
                                    weekdayShort: _weekdayAr,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(color: c.line),
        boxShadow: AppShadows.sm(c),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: c.goldDeep, size: 22),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              color: c.heading,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _WeeklyKhatmaChart extends StatelessWidget {
  const _WeeklyKhatmaChart({
    required this.history,
    required this.weekdayShort,
  });

  final Map<String, int> history;
  final List<String> weekdayShort;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();

    final days = List.generate(7, (idx) {
      final d = now.subtract(Duration(days: 6 - idx));
      final key = ArabicTextUtils.localDate(d);
      final pages = history[key] ?? 0;
      return (
        label: weekdayShort[(d.weekday - 1).clamp(0, 6)],
        pages: pages,
      );
    });

    final maxPages = days.fold<int>(
      1,
      (prev, item) => item.pages > prev ? item.pages : prev,
    );
    final anyActivity = days.any((d) => d.pages > 0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.paper,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.statsWeeklyTitle,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          if (!anyActivity)
            Text(
              AppStrings.statsWeeklyEmpty,
              style: textTheme.bodySmall,
            )
          else
            SizedBox(
              height: 128,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final item in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (item.pages > 0)
                              Text(
                                arNum(item.pages),
                                style: textTheme.labelSmall?.copyWith(
                                  color: c.goldDeep,
                                ),
                              ),
                            const SizedBox(height: AppSpacing.xs),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: item.pages == 0
                                      ? 0.08
                                      : (item.pages / maxPages).clamp(0.15, 1.0),
                                  child: Container(
                                    width: 18,
                                    decoration: BoxDecoration(
                                      color: item.pages == 0
                                          ? c.surfaceAlt
                                          : c.gold,
                                      borderRadius: AppRadius.pillAll,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              item.label,
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
