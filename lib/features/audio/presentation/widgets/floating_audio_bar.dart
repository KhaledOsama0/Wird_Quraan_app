import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/ward_audio_engine.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import 'audio_player_sheet.dart';

/// Persistent compact mini-player anchored above the bottom navigation
/// (or below content on wider screens) on Quran, Mushaf, and Read screens.
class FloatingAudioBar extends StatelessWidget {
  const FloatingAudioBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AudioCubit, AudioState>(
      listenWhen: (prev, curr) => prev.notice?.id != curr.notice?.id,
      listener: (context, state) {
        final notice = state.notice;
        if (notice != null) {
          AppSnackBar.show(context, notice.message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<AudioCubit>();
        final isBuffering = state.status == AudioEngineStatus.loading ||
            state.status == AudioEngineStatus.buffering;

        final trackTitle = state.currentAyah != null
            ? '${state.surahName} · الآية ${arNum(state.currentAyah!)}'
            : state.surahName;

        return Material(
          color: colors.surface,
          elevation: 2,
          borderRadius: AppRadius.mediumAll,
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: AppRadius.mediumAll,
              border: Border.all(
                color: colors.goldDeep,
                width: AppDimensions.borderThin,
              ),
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  colors.surface,
                  colors.surfaceAlt,
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: state.effectiveDuration != null ? state.seekProgress : 0,
                  minHeight: 2.5,
                  backgroundColor: colors.line,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.gold),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => showAudioPlayerSheet(context),
                          borderRadius: AppRadius.smallAll,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.symmetric(
                              vertical: AppSpacing.xs,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  trackTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleSmall?.copyWith(
                                    color: colors.heading,
                                  ),
                                ),
                                Text(
                                  '${state.reciter.name} · ${state.elapsedText} / ${state.durationText}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton(
                        tooltip: AppStrings.playerPrevSurah,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => cubit.moveSurah(-1),
                        icon: const Icon(Icons.skip_previous_rounded),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(40, 40),
                          maximumSize: const Size(40, 40),
                        ),
                        onPressed: cubit.togglePlayback,
                        child: isBuffering
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.forest,
                                ),
                              )
                            : Semantics(
                                label: state.playing
                                    ? AppStrings.playerPause
                                    : AppStrings.playerPlay,
                                child: Icon(
                                  state.playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 22,
                                ),
                              ),
                      ),
                      IconButton(
                        tooltip: AppStrings.playerNextSurah,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => cubit.moveSurah(1),
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                      IconButton(
                        tooltip: AppStrings.playerExpand,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => showAudioPlayerSheet(context),
                        icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
