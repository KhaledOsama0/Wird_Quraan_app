import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/data/static_data_loader.dart';
import '../../../../core/data/static_models.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/responsive_grid.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../audio/domain/audio_focus_coordinator.dart';
import '../../../audio/domain/ward_audio_engine.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../domain/models/radio_station.dart';
import '../../domain/repositories/radio_repository.dart';
import '../cubit/podcasts_radio_cubit.dart';
import '../cubit/podcasts_radio_state.dart';

typedef ExternalUrlLauncher = Future<bool> Function(Uri url);

/// Podcasts & Live Islamic Radios screen (`#podcasts`).
class PodcastsScreen extends StatefulWidget {
  const PodcastsScreen({
    super.key,
    this.cubit,
    this.urlLauncher,
  });

  final PodcastsRadioCubit? cubit;
  final ExternalUrlLauncher? urlLauncher;

  @override
  State<PodcastsScreen> createState() => _PodcastsScreenState();
}

class _PodcastsScreenState extends State<PodcastsScreen> {
  late final PodcastsRadioCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit =
        widget.cubit == null && !getIt.isRegistered<PodcastsRadioCubit>();
    _cubit = widget.cubit ??
        (getIt.isRegistered<PodcastsRadioCubit>()
            ? getIt<PodcastsRadioCubit>()
            : PodcastsRadioCubit(
                staticDataLoader: getIt<StaticDataLoader>(),
                radioRepository: getIt<RadioRepository>(),
                engine: getIt<WardAudioEngine>(),
                focusCoordinator: getIt<AudioFocusCoordinator>(),
              ));
    _cubit.ensureInitialized();
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  Future<void> _openExternalLink(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      if (mounted) AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
      return;
    }

    try {
      if (widget.urlLauncher != null) {
        final ok = await widget.urlLauncher!(uri);
        if (!ok && mounted) {
          AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
        }
        return;
      }

      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        final fallback = await launchUrl(uri);
        if (!fallback && mounted) {
          AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
        }
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(context, AppStrings.duasLinkErrorToast);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider<PodcastsRadioCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: const WardAppBar(title: AppStrings.destPodcasts),
        body: BlocBuilder<PodcastsRadioCubit, PodcastsRadioState>(
          builder: (context, state) {
            return SingleChildScrollView(
              padding: context.screen.pagePadding.add(
                const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
              ),
              child: MaxWidthContainer.dashboard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.podcastsHeroLabel,
                      style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.podcastsPageTitle,
                      style: textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.podcastsPageSubtitle,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Live Radios card
                    _RadioLiveCard(
                      state: state,
                      onSelectStation: _cubit.selectRadio,
                      onTogglePlayback: _cubit.togglePlayback,
                      onStop: _cubit.stopRadio,
                      onRetryStream: _cubit.retryStream,
                      onRetryDirectory: () =>
                          _cubit.loadRadios(forceRefresh: true),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Recommended Podcasts list
                    Text(
                      AppStrings.podcastsRecommendedHeading,
                      style: textTheme.titleLarge?.copyWith(color: c.heading),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (state.podcastsLoading)
                      const AppLoading()
                    else
                      _PodcastGrid(
                        podcasts: state.podcasts,
                        onOpenLink: _openExternalLink,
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

class _RadioLiveCard extends StatelessWidget {
  const _RadioLiveCard({
    required this.state,
    required this.onSelectStation,
    required this.onTogglePlayback,
    required this.onStop,
    required this.onRetryStream,
    required this.onRetryDirectory,
  });

  final PodcastsRadioState state;
  final ValueChanged<RadioStation> onSelectStation;
  final VoidCallback onTogglePlayback;
  final VoidCallback onStop;
  final VoidCallback onRetryStream;
  final VoidCallback onRetryDirectory;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final activeStation = state.selectedStation;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.radioLiveLabel,
                      style: textTheme.labelMedium?.copyWith(color: c.goldDeep),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeStation?.name ?? AppStrings.radioDefaultTitle,
                      style: textTheme.titleLarge?.copyWith(color: c.heading),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    onPressed: state.canToggle ? onTogglePlayback : null,
                    icon: state.isStreamLoading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.goldDeep,
                            ),
                          )
                        : Icon(
                            state.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                    label: Text(
                      state.isPlaying
                          ? AppStrings.radioPauseBtn
                          : AppStrings.radioPlayBtn,
                    ),
                  ),
                  if (state.showStopButton)
                    OutlinedButton.icon(
                      onPressed: onStop,
                      icon: const Icon(Icons.stop_rounded, size: 18),
                      label: const Text(AppStrings.radioStopBtn),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Live status banner + inline retry when stream fails
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: state.hasStreamError
                  ? c.error.withValues(alpha: 0.1)
                  : c.paper,
              borderRadius: AppRadius.smallAll,
              border: Border.all(
                color: state.hasStreamError
                    ? c.error.withValues(alpha: 0.45)
                    : (state.isPlaying ? c.gold : c.line),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  state.statusText,
                  style: textTheme.bodySmall?.copyWith(
                    color: state.hasStreamError
                        ? c.error
                        : (state.isPlaying ? c.heading : c.muted),
                    fontWeight:
                        state.isPlaying ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (state.hasStreamError)
                  TextButton.icon(
                    onPressed: onRetryStream,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(AppStrings.radioRetryBtn),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Station grid
          switch (state.directoryStatus) {
            RadioDirectoryStatus.loading => Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.goldDeep,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.radioLoadingStations,
                        style: textTheme.bodySmall?.copyWith(color: c.muted),
                      ),
                    ),
                  ],
                ),
              ),
            RadioDirectoryStatus.error => Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: c.paper,
                  borderRadius: AppRadius.mediumAll,
                  border: Border.all(color: c.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.directoryErrorMessage ??
                          AppStrings.radioStationsError,
                      style: textTheme.bodySmall?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: onRetryDirectory,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text(AppStrings.radioRetryBtn),
                    ),
                  ],
                ),
              ),
            RadioDirectoryStatus.loaded => ResponsiveCardGrid(
                spacing: AppSpacing.sm,
                children: [
                  for (final st in state.stations)
                    _RadioStationChip(
                      station: st,
                      isSelected: activeStation?.url == st.url,
                      isPlaying:
                          activeStation?.url == st.url && state.isPlaying,
                      onTap: () => onSelectStation(st),
                    ),
                ],
              ),
          },
        ],
      ),
    );
  }
}

class _RadioStationChip extends StatelessWidget {
  const _RadioStationChip({
    required this.station,
    required this.isSelected,
    required this.isPlaying,
    required this.onTap,
  });

  final RadioStation station;
  final bool isSelected;
  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? c.gold.withValues(alpha: 0.14) : c.paper,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(
          color: isSelected ? c.gold : c.line,
          width: AppDimensions.borderThin,
        ),
      ),
      child: Material(
        color: c.transparent,
        borderRadius: AppRadius.mediumAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumAll,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  station.name,
                  style: textTheme.titleSmall?.copyWith(
                    color: c.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isPlaying
                      ? AppStrings.radioPlayingBadge
                      : AppStrings.radioLiveBadge,
                  style: textTheme.labelSmall?.copyWith(
                    color: isPlaying ? c.success : c.goldDeep,
                    fontWeight: FontWeight.w800,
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

class _PodcastGrid extends StatelessWidget {
  const _PodcastGrid({
    required this.podcasts,
    required this.onOpenLink,
  });

  final List<PodcastItem> podcasts;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = WindowSize.fromWidth(width) == WindowSize.compact ? 1 : 2;
        final itemWidth = (width - AppSpacing.lg * (columns - 1)) / columns;

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            for (final item in podcasts)
              SizedBox(
                width: itemWidth > 0 ? itemWidth : width,
                child: _PodcastCard(
                  item: item,
                  onOpenLink: onOpenLink,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PodcastCard extends StatelessWidget {
  const _PodcastCard({
    required this.item,
    required this.onOpenLink,
  });

  final PodcastItem item;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SectionCard(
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
                item.title,
                style: textTheme.titleLarge?.copyWith(color: c.heading),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: c.gold.withValues(alpha: 0.16),
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  item.tag,
                  style: textTheme.labelSmall?.copyWith(
                    color: c.goldDeep,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            item.desc,
            style: textTheme.bodyMedium?.copyWith(
              color: c.muted,
              height: 1.7,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final link in item.links)
                OutlinedButton.icon(
                  onPressed: () => onOpenLink(link.url),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: Text('${link.label} ↗'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
