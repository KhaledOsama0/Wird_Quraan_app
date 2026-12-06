import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../quran/domain/models/reciter.dart';
import '../../../quran/presentation/cubit/surah_index_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_state.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/audio_cubit.dart';
import '../cubit/audio_state.dart';
import '../widgets/audio_player_sheet.dart';

/// Displays active and completed offline MP3 recitations with play & delete actions.
class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    if (mb >= 1) {
      return '${arNum(mb.toStringAsFixed(1))} م.ب';
    }
    final kb = (bytes / 1024).round().clamp(1, 999);
    return '${arNum(kb)} ك.ب';
  }

  String _surahTitle(BuildContext context, int surahNumber) {
    final idxState = context.read<SurahIndexCubit>().state;
    if (idxState is SurahIndexLoaded) {
      final matches = idxState.allSurahs.where((s) => s.number == surahNumber);
      if (matches.isNotEmpty) return matches.first.name;
    }
    return 'سورة ${arNum(surahNumber)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.destDownloads),
      body: BlocBuilder<AudioCubit, AudioState>(
        builder: (context, state) {
          final cubit = context.read<AudioCubit>();
          final active = state.downloads.active.values.toList(growable: false);
          final items = state.downloads.items;

          if (active.isEmpty && items.isEmpty) {
            return const AppEmpty(
              message: AppStrings.downloadsEmpty,
              icon: Icons.download_for_offline_outlined,
            );
          }

          return ListView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            children: [
              MaxWidthContainer.dashboard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (active.isNotEmpty) ...[
                      Text(
                        AppStrings.downloadsActiveSection,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final task in active) ...[
                        SectionCard(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${_surahTitle(context, task.surahNumber)} · ${Reciter.byId(task.reciterId).name}',
                                      style: textTheme.titleSmall,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: AppStrings.cancelDownload,
                                    onPressed: () => cubit.cancelDownload(
                                      task.reciterId,
                                      task.surahNumber,
                                    ),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              LinearProgressIndicator(value: task.progress),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (items.isNotEmpty) ...[
                      Text(
                        '${AppStrings.downloadsSavedSection} (${arNum(items.length)})',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final item in items) ...[
                        SectionCard(
                          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colors.surfaceAlt,
                                  borderRadius: AppRadius.smallAll,
                                  border: Border.all(color: colors.goldDeep),
                                ),
                                child: Center(
                                  child: Text(
                                    arNum(item.surahNumber),
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colors.goldDeep,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _surahTitle(context, item.surahNumber),
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${Reciter.byId(item.reciterId).name} · ${_formatBytes(item.bytes)}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton.filledTonal(
                                tooltip: AppStrings.downloadsPlayOffline,
                                onPressed: () async {
                                  await cubit.playOfflineItem(item);
                                  if (context.mounted) {
                                    await showAudioPlayerSheet(context);
                                  }
                                },
                                icon: const Icon(Icons.play_arrow_rounded),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              IconButton(
                                tooltip: AppStrings.removeLabel,
                                onPressed: () => cubit.deleteDownload(
                                  item.reciterId,
                                  item.surahNumber,
                                ),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  color: colors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
