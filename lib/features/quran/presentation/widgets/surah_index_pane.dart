import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../cubit/surah_index_cubit.dart';
import '../cubit/surah_index_state.dart';

/// Displays the 114-surah index, search bar, filters, favorites, and last-read card.
class SurahIndexPane extends StatefulWidget {
  const SurahIndexPane({
    super.key,
    required this.onOpenSurah,
    required this.onOpenSearch,
    this.highlightSelected = false,
  });

  final void Function(int surahNumber, {int? targetAyah}) onOpenSurah;
  final VoidCallback onOpenSearch;
  final bool highlightSelected;

  @override
  State<SurahIndexPane> createState() => _SurahIndexPaneState();
}

class _SurahIndexPaneState extends State<SurahIndexPane> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<SurahIndexCubit, SurahIndexState>(
      builder: (context, state) {
        return switch (state) {
          SurahIndexLoading() =>
            const AppLoading(message: AppStrings.loadingSurahs),
          SurahIndexError(:final message) => AppError(
              message: message,
              onRetry: () => context.read<SurahIndexCubit>().load(),
            ),
          final SurahIndexLoaded loaded => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (loaded.resumePosition case final resume?) ...[
                          SectionCard(
                            backgroundColor: colors.surfaceAlt,
                            borderColor: colors.goldDeep,
                            padding: const EdgeInsetsDirectional.all(
                              AppSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  resume.isBookmark
                                      ? AppStrings.savedBookmarkBadge
                                      : AppStrings.lastReadBadge,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.goldDeep,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${resume.surahName} · الآية ${arNum(resume.ayahNumber)}',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: FilledButton(
                                    onPressed: () => widget.onOpenSurah(
                                      resume.surahNumber,
                                      targetAyah: resume.ayahNumber,
                                    ),
                                    child: const Text(AppStrings.resumeReading),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        Text(
                          AppStrings.quranSubtitle,
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _searchController,
                          onChanged: (value) => context
                              .read<SurahIndexCubit>()
                              .setSearchQuery(value),
                          decoration: InputDecoration(
                            hintText: AppStrings.searchSurahHint,
                            prefixIcon: const Icon(Icons.search_rounded),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    tooltip: AppStrings.closeLabel,
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<SurahIndexCubit>()
                                          .setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: widget.onOpenSearch,
                          icon: const Icon(Icons.manage_search_rounded),
                          label: const Text(AppStrings.searchQuranCta),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _FilterChip(
                              label: AppStrings.filterAllSurahs,
                              selected: loaded.filter == SurahFilter.all,
                              onTap: () => context
                                  .read<SurahIndexCubit>()
                                  .setFilter(SurahFilter.all),
                            ),
                            _FilterChip(
                              label: AppStrings.filterMeccan,
                              selected: loaded.filter == SurahFilter.meccan,
                              onTap: () => context
                                  .read<SurahIndexCubit>()
                                  .setFilter(SurahFilter.meccan),
                            ),
                            _FilterChip(
                              label: AppStrings.filterMedinan,
                              selected: loaded.filter == SurahFilter.medinan,
                              onTap: () => context
                                  .read<SurahIndexCubit>()
                                  .setFilter(SurahFilter.medinan),
                            ),
                            _FilterChip(
                              label: AppStrings.filterFavorites,
                              selected: loaded.filter == SurahFilter.favorites,
                              onTap: () => context
                                  .read<SurahIndexCubit>()
                                  .setFilter(SurahFilter.favorites),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${arNum(loaded.filteredSurahs.length)} سورة',
                          style: textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                if (loaded.filteredSurahs.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmpty(
                      title: AppStrings.emptyTitle,
                      message: loaded.filter == SurahFilter.favorites
                          ? AppStrings.noFavoriteSurahs
                          : AppStrings.noMatchingSurah,
                      icon: Icons.menu_book_outlined,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    sliver: SliverList.separated(
                      itemCount: loaded.filteredSurahs.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final surah = loaded.filteredSurahs[index];
                        final isFavorite =
                            loaded.favorites.contains(surah.number);
                        final isSelected = widget.highlightSelected &&
                            loaded.selectedSurahNumber == surah.number;

                        return SectionCard(
                          onTap: () => widget.onOpenSurah(surah.number),
                          backgroundColor:
                              isSelected ? colors.surfaceAlt : colors.surface,
                          borderColor:
                              isSelected ? colors.goldDeep : colors.line,
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: AppDimensions.minTapTarget,
                                height: AppDimensions.minTapTarget,
                                alignment: AlignmentDirectional.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.gold
                                      : colors.surfaceAlt,
                                  borderRadius: AppRadius.smallAll,
                                  border: Border.all(
                                    color: colors.goldDeep,
                                    width: AppDimensions.borderThin,
                                  ),
                                ),
                                child: Text(
                                  arNum(surah.number),
                                  style: textTheme.labelLarge?.copyWith(
                                    color: isSelected
                                        ? colors.forest
                                        : colors.heading,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surah.name,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    Text(
                                      '${surah.isMeccan ? AppStrings.filterMeccan : AppStrings.filterMedinan} · ${arNum(surah.numberOfAyahs)} آيات',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Semantics(
                                button: true,
                                label:
                                    '${AppStrings.toggleFavoriteSemantic} ${surah.name}',
                                child: IconButton(
                                  tooltip: AppStrings.toggleFavoriteSemantic,
                                  onPressed: () async {
                                    final added = await context
                                        .read<SurahIndexCubit>()
                                        .toggleFavorite(surah.number);
                                    if (context.mounted) {
                                      AppSnackBar.show(
                                        context,
                                        added
                                            ? AppStrings.addedToFavorites
                                            : AppStrings.removedFromFavorites,
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    isFavorite
                                        ? Icons.favorite_rounded
                                        : Icons.favorite_border_rounded,
                                    color: isFavorite
                                        ? colors.goldDeep
                                        : colors.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
        };
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
