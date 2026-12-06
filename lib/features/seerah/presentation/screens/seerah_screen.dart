import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/seerah_cubit.dart';
import '../cubit/seerah_state.dart';
import 'seerah_detail_screen.dart';

/// Seerah timeline (`#seerah`) grouped by era with era filter chips.
/// Compact widths push [SeerahDetailScreen]; expanded widths show master-detail.
class SeerahScreen extends StatefulWidget {
  const SeerahScreen({super.key, this.cubit});

  final SeerahCubit? cubit;

  @override
  State<SeerahScreen> createState() => _SeerahScreenState();
}

class _SeerahScreenState extends State<SeerahScreen> {
  late final SeerahCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null && !getIt.isRegistered<SeerahCubit>();
    _cubit = widget.cubit ??
        (getIt.isRegistered<SeerahCubit>()
            ? getIt<SeerahCubit>()
            : SeerahCubit(staticDataLoader: getIt<StaticDataLoader>()));
    _cubit.ensureLoaded();
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isExpanded = context.screen.isExpanded;

    return BlocProvider<SeerahCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: const WardAppBar(title: AppStrings.destSeerah),
        body: BlocBuilder<SeerahCubit, SeerahState>(
          builder: (context, state) {
            if (state.isLoading && state.events.isEmpty) {
              return const AppLoading();
            }

            final filterOptions = <MapEntry<String, String>>[
              const MapEntry('all', AppStrings.seerahFilterAll),
              ...state.eraLabels.entries,
            ];
            final groups = state.groupedEvents;
            final ordered = state.orderedFilteredEvents;
            final selected = state.selectedEvent;

            final headerWidget = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.seerahHeroLabel,
                  style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.seerahPageTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.seerahPageSubtitle,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final entry in filterOptions)
                      ChoiceChip(
                        label: Text(entry.value),
                        selected: state.activeEra == entry.key,
                        onSelected: (_) => _cubit.selectEra(entry.key),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            );

            if (groups.isEmpty) {
              return SingleChildScrollView(
                padding: context.screen.pagePadding.add(
                  const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
                ),
                child: MaxWidthContainer.dashboard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      headerWidget,
                      Center(
                        child: Text(
                          AppStrings.seerahEmptyMsg,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (isExpanded && selected != null) {
              final idx = ordered.indexWhere((e) => e.id == selected.id);
              final prev = idx > 0 ? ordered[idx - 1] : null;
              final next = (idx != -1 && idx + 1 < ordered.length)
                  ? ordered[idx + 1]
                  : null;

              return SingleChildScrollView(
                padding: context.screen.pagePadding.add(
                  const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
                ),
                child: MaxWidthContainer.dashboard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      headerWidget,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _GroupedTimelineList(
                              groups: groups,
                              selectedId: selected.id,
                              onSelect: (ev) => _cubit.selectEvent(ev.id),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            flex: 6,
                            child: SeerahDetailContent(
                              event: selected,
                              eraLabel: state.labelForEra(selected.era),
                              positionIndex: idx < 0 ? 0 : idx,
                              totalCount: ordered.length,
                              previousEvent: prev,
                              nextEvent: next,
                              onSelectPrevious:
                                  prev != null ? _cubit.selectPrevious : null,
                              onSelectNext:
                                  next != null ? _cubit.selectNext : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: context.screen.pagePadding.add(
                const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
              ),
              child: MaxWidthContainer.dashboard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    headerWidget,
                    _GroupedTimelineList(
                      groups: groups,
                      selectedId: selected?.id,
                      onSelect: (ev) {
                        _cubit.selectEvent(ev.id);
                        context.push(AppRoutes.seerahDetailLocation(ev.id));
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GroupedTimelineList extends StatelessWidget {
  const _GroupedTimelineList({
    required this.groups,
    required this.selectedId,
    required this.onSelect,
  });

  final List<SeerahEraGroup> groups;
  final String? selectedId;
  final ValueChanged<SeerahEvent> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var gi = 0; gi < groups.length; gi++) ...[
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: gi == 0 ? 0 : AppSpacing.lg,
              bottom: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: c.goldDeep,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    groups[gi].eraLabel,
                    style: textTheme.titleMedium?.copyWith(
                      color: c.heading,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  arNum(groups[gi].events.length),
                  style: textTheme.labelMedium?.copyWith(
                    color: c.goldDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          for (final ev in groups[gi].events) ...[
            _SeerahTimelineCard(
              event: ev,
              isSelected: ev.id == selectedId,
              onTap: () => onSelect(ev),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ],
    );
  }
}

class _SeerahTimelineCard extends StatelessWidget {
  const _SeerahTimelineCard({
    required this.event,
    required this.isSelected,
    required this.onTap,
  });

  final SeerahEvent event;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? c.gold.withValues(alpha: 0.13) : c.paper,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(
          color: isSelected ? c.gold : c.line,
          width: AppDimensions.borderThin,
        ),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.mediumAll,
        child: Material(
          color: c.transparent,
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 4,
                    color: isSelected ? c.goldDeep : c.goldLight,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            event.date,
                            style: textTheme.labelMedium?.copyWith(
                              color: c.goldDeep,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            event.title,
                            style: textTheme.titleSmall?.copyWith(
                              color: c.heading,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            event.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
