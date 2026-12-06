import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/adaptive_sheet.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../quran/domain/models/reciter.dart';
import '../../domain/ward_audio_engine.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';

/// Opens the full Quran recitation player in an adaptive bottom sheet / dialog.
Future<void> showAudioPlayerSheet(BuildContext context) {
  final rootContext = context;
  return showAdaptiveSheet<void>(
    context: context,
    builder: (sheetContext) {
      return BlocProvider<AudioCubit>.value(
        value: rootContext.read<AudioCubit>(),
        child: AudioPlayerSheetView(parentContext: rootContext),
      );
    },
  );
}

class AudioPlayerSheetView extends StatelessWidget {
  const AudioPlayerSheetView({super.key, required this.parentContext});

  final BuildContext parentContext;

  static const List<double> _speeds = [0.75, 1.0, 1.25, 1.5];
  static const List<int> _repeatCounts = [1, 2, 3, 5, 10];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: BlocBuilder<AudioCubit, AudioState>(
        builder: (context, state) {
          final cubit = context.read<AudioCubit>();
          final dur = state.effectiveDuration;
          final hasDuration = dur != null && dur > Duration.zero;
          final isBuffering = state.status == AudioEngineStatus.loading ||
              state.status == AudioEngineStatus.buffering;
          final activeDl = state.activeCurrentDownload;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sheet header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.playerTitle,
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: AppStrings.destDownloads,
                    onPressed: () {
                      Navigator.of(context).pop();
                      parentContext.push(AppRoutes.downloads);
                    },
                    icon: const Icon(Icons.download_for_offline_outlined),
                  ),
                  IconButton(
                    tooltip: AppStrings.closeLabel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Recitation banner card
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [colors.forest, colors.forest2],
                  ),
                  borderRadius: AppRadius.largeAll,
                  border: Border.all(
                    color: colors.gold,
                    width: AppDimensions.borderThin,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.playerNowReciting,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.goldLight,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      state.surahName,
                      textAlign: TextAlign.center,
                      style: WardTypography.quranBody(
                        colors,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: colors.appBarFg,
                      ).copyWith(height: 1.4),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      alignment: WrapAlignment.center,
                      children: [
                        if (state.currentAyah != null)
                          Chip(
                            label: Text('الآية ${arNum(state.currentAyah!)}'),
                          ),
                        if (state.isCurrentDownloaded)
                          const Chip(
                            avatar: Icon(Icons.offline_pin_rounded, size: 16),
                            label: Text(AppStrings.downloadedBadge),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Reciter picker
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: AppStrings.playerReciterLabel,
                  prefixIcon: Icon(Icons.record_voice_over_rounded),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: state.reciterId,
                    isExpanded: true,
                    isDense: true,
                    items: [
                      for (final r in Reciter.all)
                        DropdownMenuItem<String>(
                          value: r.id,
                          child: Text(r.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        cubit.changeReciter(value);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Seek bar + times
              Slider(
                value: hasDuration ? state.seekProgress : 0,
                onChanged: hasDuration ? cubit.seekToRatio : null,
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.sm,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    Text(state.elapsedText, style: textTheme.bodySmall),
                    Text(state.durationText, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Transport controls
              Center(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  children: [
                    IconButton.outlined(
                      tooltip: AppStrings.playerPrevSurah,
                      onPressed: () => cubit.moveSurah(-1),
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    IconButton.outlined(
                      tooltip: AppStrings.playerRewind10,
                      onPressed: () => cubit.seekBySeconds(-10),
                      icon: const Icon(Icons.replay_10_rounded),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(56, 56),
                        maximumSize: const Size(56, 56),
                      ),
                      onPressed: cubit.togglePlayback,
                      child: isBuffering
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: colors.forest,
                              ),
                            )
                          : Icon(
                              state.playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 32,
                            ),
                    ),
                    IconButton.outlined(
                      tooltip: AppStrings.playerForward10,
                      onPressed: () => cubit.seekBySeconds(10),
                      icon: const Icon(Icons.forward_10_rounded),
                    ),
                    IconButton.outlined(
                      tooltip: AppStrings.playerNextSurah,
                      onPressed: () => cubit.moveSurah(1),
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Ayah timing navigation & repeat
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: AppRadius.mediumAll,
                  border: Border.all(color: colors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      state.hasTimings
                          ? AppStrings.playerTimingsAvailableNote
                          : AppStrings.playerControlsNote,
                      style: textTheme.bodySmall?.copyWith(color: colors.muted),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed:
                              state.hasTimings ? () => cubit.moveAyah(-1) : null,
                          icon: const Icon(Icons.arrow_back_rounded, size: 18),
                          label: const Text(AppStrings.playerPrevAyah),
                        ),
                        OutlinedButton.icon(
                          onPressed:
                              state.hasTimings ? () => cubit.moveAyah(1) : null,
                          icon:
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: const Text(AppStrings.playerNextAyah),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsetsDirectional.zero,
                      title: const Text(AppStrings.playerRepeatAyah),
                      value: state.repeatAyahEnabled,
                      onChanged: state.hasTimings
                          ? (v) => cubit.setRepeatAyah(enabled: v)
                          : null,
                    ),
                    if (state.hasTimings) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${AppStrings.playerRepeatCount}:',
                            style: textTheme.labelLarge,
                          ),
                          for (final c in _repeatCounts)
                            ChoiceChip(
                              label: Text(arNum(c)),
                              selected: state.repeatAyahCount == c,
                              onSelected: (_) =>
                                  cubit.setRepeatAyah(count: c),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Speed, repeat surah & volume
              Text(AppStrings.playerSpeed, style: textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final spd in _speeds)
                    ChoiceChip(
                      label: Text('${arNum(spd)}×'),
                      selected: (state.speed - spd).abs() < 0.05,
                      onSelected: (_) => cubit.setSpeed(spd),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsetsDirectional.zero,
                title: const Text(AppStrings.playerRepeatSurah),
                value: state.repeatSurah,
                onChanged: (_) => cubit.toggleRepeatSurah(),
              ),
              Row(
                children: [
                  const Icon(Icons.volume_up_rounded, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text(AppStrings.playerVolume, style: textTheme.labelLarge),
                  Expanded(
                    child: Slider(
                      value: state.volume,
                      onChanged: cubit.setVolume,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),

              // Offline download section
              if (activeDl != null) ...[
                LinearProgressIndicator(value: activeDl.progress),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        activeDl.progress != null
                            ? '${arNum((activeDl.progress! * 100).round())}٪'
                            : AppStrings.downloadStartedToast,
                        style: textTheme.bodySmall,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => cubit.cancelDownload(
                        activeDl.reciterId,
                        activeDl.surahNumber,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                      label: const Text(AppStrings.cancelDownload),
                    ),
                  ],
                ),
              ] else if (state.isCurrentDownloaded) ...[
                OutlinedButton.icon(
                  onPressed: () => cubit.deleteDownload(
                    state.reciterId,
                    state.surahNumber,
                  ),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text(
                    '${AppStrings.downloadedBadge} — ${AppStrings.removeLabel}',
                  ),
                ),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: cubit.downloadCurrentSurah,
                  icon: const Icon(Icons.download_rounded),
                  label: const Text(AppStrings.downloadSurah),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                state.statusText,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
          );
        },
      ),
    );
  }
}
