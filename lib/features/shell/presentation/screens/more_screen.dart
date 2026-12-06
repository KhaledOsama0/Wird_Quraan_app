import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/responsive_grid.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/widgets/section_card.dart';
import '../widgets/ward_app_bar.dart';

@immutable
class _MoreItem {
  const _MoreItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}

/// "المزيد" hub listing all 10 secondary destinations from Task 1.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const List<_MoreItem> _items = [
    _MoreItem(
      title: AppStrings.destMushaf,
      subtitle: AppStrings.destMushafDesc,
      icon: Icons.menu_book_rounded,
      route: AppRoutes.mushaf,
    ),
    _MoreItem(
      title: AppStrings.destReading,
      subtitle: AppStrings.destReadingDesc,
      icon: Icons.chrome_reader_mode_rounded,
      route: AppRoutes.reading,
    ),
    _MoreItem(
      title: AppStrings.destDuas,
      subtitle: AppStrings.destDuasDesc,
      icon: Icons.volunteer_activism_rounded,
      route: AppRoutes.duas,
    ),
    _MoreItem(
      title: AppStrings.destSeerah,
      subtitle: AppStrings.destSeerahDesc,
      icon: Icons.history_edu_rounded,
      route: AppRoutes.seerah,
    ),
    _MoreItem(
      title: AppStrings.destPodcasts,
      subtitle: AppStrings.destPodcastsDesc,
      icon: Icons.podcasts_rounded,
      route: AppRoutes.podcasts,
    ),
    _MoreItem(
      title: AppStrings.destTasbeeh,
      subtitle: AppStrings.destTasbeehDesc,
      icon: Icons.touch_app_rounded,
      route: AppRoutes.tasbeeh,
    ),
    _MoreItem(
      title: AppStrings.destKhatma,
      subtitle: AppStrings.destKhatmaDesc,
      icon: Icons.task_alt_rounded,
      route: AppRoutes.khatma,
    ),
    _MoreItem(
      title: AppStrings.destStats,
      subtitle: AppStrings.destStatsDesc,
      icon: Icons.insights_rounded,
      route: AppRoutes.stats,
    ),
    _MoreItem(
      title: AppStrings.destSaved,
      subtitle: AppStrings.destSavedDesc,
      icon: Icons.bookmarks_rounded,
      route: AppRoutes.saved,
    ),
    _MoreItem(
      title: AppStrings.destDownloads,
      subtitle: AppStrings.destDownloadsDesc,
      icon: Icons.download_for_offline_rounded,
      route: AppRoutes.downloads,
    ),
    _MoreItem(
      title: AppStrings.destSettings,
      subtitle: AppStrings.destSettingsDesc,
      icon: Icons.settings_rounded,
      route: AppRoutes.settings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final allItems = [
      ..._items,
      if (kDebugMode) ...[
        const _MoreItem(
          title: AppStrings.openDesignGallery,
          subtitle: AppStrings.openDesignGalleryDesc,
          icon: Icons.palette_outlined,
          route: AppRoutes.designGallery,
        ),
        const _MoreItem(
          title: AppStrings.debugDataTitle,
          subtitle: AppStrings.debugDataDesc,
          icon: Icons.storage_rounded,
          route: AppRoutes.debugData,
        ),
      ],
    ];

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.navMore),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
        child: PagePadding(
          child: MaxWidthContainer.dashboard(
            child: ResponsiveCardGrid(
              children: [
                for (final item in allItems)
                  SectionCard(
                    onTap: () => context.push(item.route),
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: AppDimensions.minTapTarget,
                          height: AppDimensions.minTapTarget,
                          decoration: BoxDecoration(
                            color: colors.surfaceAlt,
                            borderRadius: AppRadius.mediumAll,
                            border: Border.all(
                              color: colors.goldDeep,
                              width: AppDimensions.borderThin,
                            ),
                          ),
                          child: Icon(item.icon, color: colors.goldDeep),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: textTheme.titleMedium),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                item.subtitle,
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.muted,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
