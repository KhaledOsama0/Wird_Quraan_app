import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/seerah_cubit.dart';
import '../cubit/seerah_state.dart';

/// Shared reusable view rendering a single Seerah event's full text, lessons,
/// source attribution, and previous/next navigation controls.
class SeerahDetailContent extends StatelessWidget {
  const SeerahDetailContent({
    super.key,
    required this.event,
    required this.eraLabel,
    required this.positionIndex,
    required this.totalCount,
    this.previousEvent,
    this.nextEvent,
    this.onSelectPrevious,
    this.onSelectNext,
  });

  final SeerahEvent event;
  final String eraLabel;
  final int positionIndex;
  final int totalCount;
  final SeerahEvent? previousEvent;
  final SeerahEvent? nextEvent;
  final VoidCallback? onSelectPrevious;
  final VoidCallback? onSelectNext;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SectionCard(
      backgroundColor: c.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: c.gold.withValues(alpha: 0.16),
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  eraLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: c.goldDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${arNum(positionIndex + 1)} / ${arNum(totalCount)}',
                style: textTheme.labelMedium?.copyWith(color: c.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            event.title,
            style: WardTypography.quranBody(
              c,
              fontSize: 25,
              fontWeight: FontWeight.w700,
              color: c.heading,
            ).copyWith(height: 1.45),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            event.date,
            style: textTheme.labelLarge?.copyWith(
              color: c.goldDeep,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            event.summary,
            style: textTheme.bodyLarge?.copyWith(
              color: c.ink,
              height: 1.9,
            ),
          ),
          if (event.lessons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.mediumAll,
                border: Border.all(color: c.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.seerahLessonsTitle,
                    style: textTheme.titleSmall?.copyWith(
                      color: c.heading,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final lesson in event.lessons) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 7,
                            end: AppSpacing.sm,
                          ),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: c.goldDeep,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            lesson,
                            style: textTheme.bodyMedium?.copyWith(
                              color: c.ink,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (lesson != event.lessons.last)
                      const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.seerahSourceNote,
            style: textTheme.bodySmall?.copyWith(color: c.muted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Divider(color: c.line, height: 1),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: previousEvent != null ? onSelectPrevious : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text(AppStrings.seerahPrevEvent),
              ),
              FilledButton.icon(
                onPressed: nextEvent != null ? onSelectNext : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text(AppStrings.seerahNextEvent),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dedicated full-text event detail screen for compact navigation and deep links.
class SeerahDetailScreen extends StatefulWidget {
  const SeerahDetailScreen({
    super.key,
    required this.eventId,
    this.cubit,
  });

  final String eventId;
  final SeerahCubit? cubit;

  @override
  State<SeerahDetailScreen> createState() => _SeerahDetailScreenState();
}

class _SeerahDetailScreenState extends State<SeerahDetailScreen> {
  late final SeerahCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null && !getIt.isRegistered<SeerahCubit>();
    _cubit = widget.cubit ?? getIt<SeerahCubit>();
    _cubit.ensureLoaded();
    _cubit.selectEvent(widget.eventId);
  }

  @override
  void didUpdateWidget(covariant SeerahDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventId != widget.eventId) {
      _cubit.selectEvent(widget.eventId);
    }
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
    return BlocProvider<SeerahCubit>.value(
      value: _cubit,
      child: BlocBuilder<SeerahCubit, SeerahState>(
        builder: (context, state) {
          if (state.isLoading && state.events.isEmpty) {
            return const Scaffold(
              appBar: WardAppBar(title: AppStrings.destSeerah),
              body: AppLoading(),
            );
          }

          final ordered = state.orderedFilteredEvents.isNotEmpty
              ? state.orderedFilteredEvents
              : state.events;
          var idx = ordered.indexWhere((e) => e.id == widget.eventId);
          final navList = idx != -1 ? ordered : state.events;
          if (idx == -1) {
            idx = navList.indexWhere((e) => e.id == widget.eventId);
          }
          if (idx == -1 && navList.isNotEmpty) {
            idx = 0;
          }

          final current = navList.isNotEmpty ? navList[idx] : null;
          final prev = idx > 0 ? navList[idx - 1] : null;
          final next =
              (idx != -1 && idx + 1 < navList.length) ? navList[idx + 1] : null;

          return Scaffold(
            appBar: WardAppBar(
              title: current?.title ?? AppStrings.destSeerah,
            ),
            body: current == null
                ? Center(
                    child: Text(
                      AppStrings.seerahEmptyMsg,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : SingleChildScrollView(
                    padding: context.screen.pagePadding.add(
                      const EdgeInsetsDirectional.symmetric(
                        vertical: AppSpacing.lg,
                      ),
                    ),
                    child: MaxWidthContainer.reading(
                      child: SeerahDetailContent(
                        event: current,
                        eraLabel: state.labelForEra(current.era),
                        positionIndex: idx,
                        totalCount: navList.length,
                        previousEvent: prev,
                        nextEvent: next,
                        onSelectPrevious: prev == null
                            ? null
                            : () {
                                _cubit.selectEvent(prev.id);
                                context.pushReplacement(
                                  AppRoutes.seerahDetailLocation(prev.id),
                                );
                              },
                        onSelectNext: next == null
                            ? null
                            : () {
                                _cubit.selectEvent(next.id);
                                context.pushReplacement(
                                  AppRoutes.seerahDetailLocation(next.id),
                                );
                              },
                      ),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
