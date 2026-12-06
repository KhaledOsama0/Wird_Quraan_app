import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../azkar/presentation/cubit/azkar_cubit.dart';
import '../../../azkar/presentation/cubit/azkar_state.dart';
import '../../../khatma/presentation/cubit/khatma_cubit.dart';
import '../../../khatma/presentation/cubit/khatma_state.dart';
import '../../../prayer/domain/models/prayer_day.dart';
import '../../../prayer/presentation/cubit/prayer_cubit.dart';
import '../../../prayer/presentation/cubit/prayer_state.dart';
import '../../../quran/presentation/cubit/surah_index_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_state.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

/// Home dashboard (`#home`) aggregating greeting, deterministic Verse of the Day,
/// continue-reading bookmark/lastRead resume hook, live next prayer countdown,
/// today's Azkar progress, Khatma plan progress, and quick shortcuts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<HomeCubit>().refreshReadingState();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<HomeCubit>().refreshReadingState();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    return hour < 15
        ? AppStrings.homeGreetingMorning
        : AppStrings.homeGreetingEvening;
  }

  String _surahLabel(int surahNumber, SurahIndexState surahState) {
    if (surahState is SurahIndexLoaded) {
      for (final s in surahState.allSurahs) {
        if (s.number == surahNumber) return s.name;
      }
    }
    return 'سورة ${arNum(surahNumber)}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(
        title: AppStrings.navHome,
        showBrandEmblem: true,
      ),
      body: BlocListener<SurahIndexCubit, SurahIndexState>(
        listener: (context, _) {
          context.read<HomeCubit>().refreshReadingState();
        },
        child: SingleChildScrollView(
          padding: context.screen.pagePadding.add(
            const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
          ),
          child: MaxWidthContainer.dashboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Greeting Hero Card
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [c.forest, c.forest2],
                    ),
                    borderRadius: AppRadius.largeAll,
                    border: Border.all(color: c.gold),
                    boxShadow: AppShadows.medium(c),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: c.forest3,
                          borderRadius: AppRadius.pillAll,
                          border: Border.all(
                            color: c.gold.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          '${_greetingText()} · ${AppStrings.appHeroBadge}',
                          style: textTheme.labelMedium?.copyWith(
                            color: c.goldLight,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.homeHeroTitle,
                        style: textTheme.headlineLarge?.copyWith(
                          color: c.appBarFg,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        AppStrings.homeHeroSubtitle,
                        style: textTheme.bodyMedium?.copyWith(
                          color: c.goldLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // 2. Deterministic Verse of the Day Card
                BlocBuilder<HomeCubit, HomeState>(
                  buildWhen: (prev, curr) =>
                      prev.currentVerse != curr.currentVerse,
                  builder: (context, homeState) {
                    final verse = homeState.currentVerse;
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: c.paper,
                        borderRadius: AppRadius.largeAll,
                        border: Border.all(color: c.gold),
                        boxShadow: AppShadows.sm(c),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              Text(
                                AppStrings.homeDailyVerseSectionLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  color: c.goldDeep,
                                ),
                              ),
                              OutlinedButton(
                                onPressed: verse == null
                                    ? null
                                    : () => context
                                        .read<HomeCubit>()
                                        .nextDailyVerse(),
                                child: const Text(
                                  AppStrings.homeDailyVerseNextBtn,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            verse?.text ?? AppStrings.quranFontSample,
                            textAlign: TextAlign.center,
                            style: WardTypography.quranBody(
                              c,
                              fontSize: 22,
                              color: c.heading,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            verse?.ref ?? AppStrings.quranFontRef,
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.lg),

                // 3. Continue Reading & Live Dashboard Cards (2-col on wider screens)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCols = constraints.maxWidth >= 680;
                    final spacing = AppSpacing.md;
                    final cardWidth = twoCols
                        ? (constraints.maxWidth - spacing) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        // Continue reading / Bookmark card
                        SizedBox(
                          width: cardWidth,
                          child: BlocBuilder<HomeCubit, HomeState>(
                            buildWhen: (prev, curr) =>
                                prev.bookmark != curr.bookmark ||
                                prev.lastRead != curr.lastRead,
                            builder: (context, homeState) {
                              return BlocBuilder<SurahIndexCubit,
                                  SurahIndexState>(
                                buildWhen: (prev, curr) {
                                  final prevLoaded = prev is SurahIndexLoaded
                                      ? (prev.bookmark, prev.lastRead)
                                      : null;
                                  final currLoaded = curr is SurahIndexLoaded
                                      ? (curr.bookmark, curr.lastRead)
                                      : null;
                                  return prev.runtimeType != curr.runtimeType ||
                                      prevLoaded != currLoaded;
                                },
                                builder: (context, surahState) {
                                  final bm = (surahState is SurahIndexLoaded
                                          ? surahState.bookmark
                                          : null) ??
                                      homeState.bookmark;
                                  final lr = (surahState is SurahIndexLoaded
                                          ? surahState.lastRead
                                          : null) ??
                                      homeState.lastRead;

                                  final title = bm != null
                                      ? '${_surahLabel(bm.surah, surahState)} · الآية ${arNum(bm.ayah)} · صفحة ${arNum(bm.page)}'
                                      : (lr != null
                                          ? '${_surahLabel(lr.surah, surahState)} · الآية ${arNum(lr.ayah)}'
                                          : AppStrings.homeStartReadingHint);

                                  return _DashboardCard(
                                    icon: Icons.menu_book_rounded,
                                    title: AppStrings.homeContinueReadingTitle,
                                    subtitle: title,
                                    actionLabel: bm != null
                                        ? AppStrings.homeOpenMushafBtn
                                        : AppStrings.homeOpenReaderBtn,
                                    onTap: () {
                                      if (bm != null) {
                                        context.push(
                                          AppRoutes.mushafLocation(
                                            page: bm.page,
                                            surah: bm.surah,
                                            ayah: bm.ayah,
                                          ),
                                        );
                                      } else if (lr != null) {
                                        context.push(
                                          AppRoutes.quranReaderLocation(
                                            lr.surah,
                                            ayah: lr.ayah,
                                          ),
                                        );
                                      } else {
                                        context.go(AppRoutes.quran);
                                      }
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),

                        // Next Prayer Countdown Card
                        SizedBox(
                          width: cardWidth,
                          child: BlocBuilder<PrayerCubit, PrayerState>(
                            buildWhen: (prev, curr) =>
                                prev.nextPrayerKey != curr.nextPrayerKey ||
                                prev.countdownText != curr.countdownText ||
                                prev.locationLabel != curr.locationLabel,
                            builder: (context, prayerState) {
                              final nextKey = prayerState.nextPrayerKey;
                              final subtitle = nextKey != null
                                  ? '${AppStrings.prayerNextLabel} ${arabicPrayerName(nextKey)} (${prayerState.countdownText}) · ${prayerState.locationLabel}'
                                  : AppStrings.prayerChooseCityHeading;

                              return _DashboardCard(
                                icon: Icons.mosque_rounded,
                                title: AppStrings.navPrayer,
                                subtitle: subtitle,
                                badgeText: nextKey != null
                                    ? prayerState.countdownText
                                    : null,
                                actionLabel: AppStrings.homeOpenPrayerBtn,
                                onTap: () => context.go(AppRoutes.prayer),
                              );
                            },
                          ),
                        ),

                        // Today's Azkar Progress Card
                        SizedBox(
                          width: cardWidth,
                          child: BlocBuilder<AzkarCubit, AzkarState>(
                            buildWhen: (prev, curr) =>
                                prev.summary != curr.summary,
                            builder: (context, azkarState) {
                              final s = azkarState.summary;
                              final pct = (s.ratio * 100).round();
                              final subtitle = s.totalItems == 0
                                  ? AppStrings.loading
                                  : 'الصباح: ${arNum(s.morningCompleted)}/${arNum(s.morningTotal)} · المساء: ${arNum(s.eveningCompleted)}/${arNum(s.eveningTotal)}';

                              return _DashboardCard(
                                icon: Icons.auto_awesome_rounded,
                                title: AppStrings.homeAzkarTodayTitle,
                                subtitle: subtitle,
                                badgeText: s.totalItems > 0
                                    ? '${arNum(pct)}٪'
                                    : null,
                                progressValue: s.ratio,
                                actionLabel: AppStrings.homeOpenAzkarBtn,
                                onTap: () => context.go(AppRoutes.azkar),
                              );
                            },
                          ),
                        ),

                        // Khatma Plan Progress Card
                        SizedBox(
                          width: cardWidth,
                          child: BlocBuilder<KhatmaCubit, KhatmaState>(
                            buildWhen: (prev, curr) =>
                                prev.pages != curr.pages ||
                                prev.days != curr.days,
                            builder: (context, khatmaState) {
                              final subtitle =
                                  '${khatmaState.pagesLabel} · ${khatmaState.dailyTargetLabel}';

                              return _DashboardCard(
                                icon: Icons.task_alt_rounded,
                                title: AppStrings.homeKhatmaTitle,
                                subtitle: subtitle,
                                badgeText: khatmaState.percentLabel,
                                progressValue: khatmaState.progressRatio,
                                actionLabel: AppStrings.homeOpenKhatmaBtn,
                                onTap: () => context.push(AppRoutes.khatma),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),

                // 4. Quick Actions grid
                Text(
                  AppStrings.homeQuickActionsTitle,
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _QuickShortcutChip(
                      label: AppStrings.destMushaf,
                      icon: Icons.auto_stories_rounded,
                      onTap: () => context.push(AppRoutes.mushaf),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.navQuran,
                      icon: Icons.menu_book_rounded,
                      onTap: () => context.go(AppRoutes.quran),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destDuas,
                      icon: Icons.volunteer_activism_rounded,
                      onTap: () => context.push(AppRoutes.duas),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destTasbeeh,
                      icon: Icons.touch_app_rounded,
                      onTap: () => context.push(AppRoutes.tasbeeh),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destKhatma,
                      icon: Icons.task_alt_rounded,
                      onTap: () => context.push(AppRoutes.khatma),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destStats,
                      icon: Icons.insights_rounded,
                      onTap: () => context.push(AppRoutes.stats),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destSaved,
                      icon: Icons.favorite_rounded,
                      onTap: () => context.push(AppRoutes.saved),
                    ),
                    _QuickShortcutChip(
                      label: AppStrings.destDownloads,
                      icon: Icons.download_done_rounded,
                      onTap: () => context.push(AppRoutes.downloads),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.badgeText,
    this.progressValue,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;
  final String? badgeText;
  final double? progressValue;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: AppRadius.largeAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: c.surfaceAlt,
                    child: Icon(icon, color: c.goldDeep),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(title, style: textTheme.titleMedium),
                  ),
                  if (badgeText != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: c.surfaceAlt,
                        borderRadius: AppRadius.pillAll,
                        border: Border.all(color: c.gold),
                      ),
                      child: Text(
                        badgeText!,
                        style: textTheme.labelMedium?.copyWith(
                          color: c.goldDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(subtitle, style: textTheme.bodyMedium),
              if (progressValue != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadius.pillAll,
                  child: LinearProgressIndicator(
                    value: progressValue!.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: c.surfaceAlt,
                    color: c.gold,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '$actionLabel ←',
                  style: textTheme.labelLarge?.copyWith(color: c.goldDeep),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickShortcutChip extends StatelessWidget {
  const _QuickShortcutChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ActionChip(
      avatar: Icon(icon, size: 18, color: c.goldDeep),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
