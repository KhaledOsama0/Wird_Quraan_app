import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../audio/presentation/cubit/audio_cubit.dart';
import '../../../audio/presentation/cubit/audio_state.dart';
import '../../../audio/presentation/widgets/audio_player_sheet.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../cubit/quran_reader_cubit.dart';
import '../cubit/quran_reader_state.dart';
import '../cubit/saved_ayahs_cubit.dart';
import '../cubit/surah_index_cubit.dart';
import '../cubit/surah_index_state.dart';
import 'ayah_action_bar.dart';
import 'reader_settings_sheet.dart';
import 'tafsir_sheet.dart';

/// Reusable virtualized Quran surah reader pane used both in standalone
/// [QuranReaderScreen] and in expanded master-detail mode.
class QuranReaderPane extends StatefulWidget {
  const QuranReaderPane({
    super.key,
    required this.onSelectSurah,
  });

  final ValueChanged<int> onSelectSurah;

  @override
  State<QuranReaderPane> createState() => _QuranReaderPaneState();
}

class _QuranReaderPaneState extends State<QuranReaderPane> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};
  int _lastHandledScrollToken = -1;
  int? _lastKeyedSurah;

  @override
  void dispose() {
    _ayahKeys.clear();
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _keyForAyah(int ayahNumber) {
    return _ayahKeys.putIfAbsent(ayahNumber, GlobalKey.new);
  }

  Future<void> _scrollToAyah(QuranReaderLoaded state) async {
    final target = state.scrollToAyahNumber;
    if (target == null || state.items.isEmpty) return;

    final index =
        state.items.indexWhere((x) => x.ayah.numberInSurah == target);
    if (index < 0) return;

    // If already mounted, ensureVisible directly.
    final directContext = _ayahKeys[target]?.currentContext;
    if (directContext != null) {
      await Scrollable.ensureVisible(
        directContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.2,
      );
      return;
    }

    if (!_scrollController.hasClients) return;
    final maxExtent = _scrollController.position.maxScrollExtent;
    final estimated =
        (index / state.items.length) * (maxExtent > 0 ? maxExtent : index * 120.0);
    await _scrollController.animateTo(
      estimated.clamp(0.0, maxExtent > 0 ? maxExtent : estimated),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _ayahKeys[target]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: 0.2,
        );
      }
    });
  }

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      AppSnackBar.show(context, AppStrings.copiedToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<QuranReaderCubit, QuranReaderState>(
      listenWhen: (prev, curr) {
        if (curr is QuranReaderLoaded) {
          final tokenChanged = curr.scrollRequestToken != _lastHandledScrollToken;
          final warningAdded = curr.translationWarning != null &&
              (prev is! QuranReaderLoaded ||
                  prev.translationWarning != curr.translationWarning);
          return tokenChanged || warningAdded;
        }
        return false;
      },
      listener: (context, state) {
        if (state is QuranReaderLoaded) {
          if (_lastKeyedSurah != state.surah.number) {
            _ayahKeys.clear();
            _lastKeyedSurah = state.surah.number;
          }
          if (state.translationWarning != null) {
            AppSnackBar.show(context, state.translationWarning!);
          }
          if (state.scrollRequestToken != _lastHandledScrollToken &&
              state.scrollToAyahNumber != null) {
            _lastHandledScrollToken = state.scrollRequestToken;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                unawaited(_scrollToAyah(state));
              }
            });
          }
        }
      },
      builder: (context, state) {
        return switch (state) {
          QuranReaderLoading() =>
            const AppLoading(message: AppStrings.loadingSurahText),
          QuranReaderError(:final surahNumber, :final message) => AppError(
              message: message,
              onRetry: () =>
                  context.read<QuranReaderCubit>().loadSurah(surahNumber),
            ),
          final QuranReaderLoaded loaded => Column(
              children: [
                Expanded(
                  child: BlocBuilder<SettingsCubit, SettingsState>(
                    builder: (context, settings) {
                      return CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.lg,
                              AppSpacing.md,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: MaxWidthContainer.reading(
                                child: _SurahReaderHeader(
                                  loaded: loaded,
                                  onSelectSurah: widget.onSelectSurah,
                                  onCopySurah: () {
                                    final text = context
                                        .read<QuranReaderCubit>()
                                        .buildCopySurahText();
                                    if (text == null) {
                                      AppSnackBar.show(
                                        context,
                                        AppStrings.noAyahsToCopy,
                                      );
                                      return;
                                    }
                                    _copyText(context, text);
                                  },
                                ),
                              ),
                            ),
                          ),
                          if (loaded.showBismillah)
                            SliverPadding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.lg,
                                vertical: AppSpacing.sm,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: MaxWidthContainer.reading(
                                  child: Text(
                                    AppStrings.bismillahText,
                                    textAlign: TextAlign.center,
                                    style: WardTypography.quranBody(
                                      colors,
                                      fontSize: settings.quranFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: colors.heading,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          SliverPadding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.lg,
                            ),
                            sliver: SliverList.builder(
                              itemCount: loaded.items.length,
                              itemBuilder: (context, index) {
                                final item = loaded.items[index];
                                final isSelected = loaded.selectedAyahNumber ==
                                    item.ayah.numberInSurah;
                                return BlocBuilder<AudioCubit, AudioState>(
                                  buildWhen: (prev, curr) =>
                                      prev.surahNumber != curr.surahNumber ||
                                      prev.currentAyah != curr.currentAyah ||
                                      prev.playing != curr.playing,
                                  builder: (context, audioState) {
                                    final isPlayingAyah =
                                        audioState.surahNumber ==
                                                loaded.surah.number &&
                                            audioState.currentAyah ==
                                                item.ayah.numberInSurah &&
                                            (audioState.playing ||
                                                audioState.position >
                                                    Duration.zero);
                                    return MaxWidthContainer.reading(
                                      child: Padding(
                                        key: _keyForAyah(
                                          item.ayah.numberInSurah,
                                        ),
                                        padding:
                                            const EdgeInsetsDirectional.only(
                                          bottom: AppSpacing.sm,
                                        ),
                                        child: _AyahRowCard(
                                          item: item,
                                          fontSize: settings.quranFontSize,
                                          isSelected: isSelected,
                                          isPlayingAyah: isPlayingAyah,
                                          onTap: () async {
                                            final readerCubit = context
                                                .read<QuranReaderCubit>();
                                            await readerCubit.selectAyah(
                                              item.ayah.numberInSurah,
                                            );
                                            if (loaded.showTafsirOnTap &&
                                                context.mounted) {
                                              await showTafsirSheet(
                                                context,
                                                surahNumber:
                                                    loaded.surah.number,
                                                ayahNumber:
                                                    item.ayah.numberInSurah,
                                                surahName: loaded.surah.name,
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.xl,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: MaxWidthContainer.reading(
                                child: SectionCard(
                                  backgroundColor: colors.surfaceAlt,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        AppStrings.readerFooterHint,
                                        style: textTheme.bodySmall,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      BlocBuilder<AudioCubit, AudioState>(
                                        buildWhen: (p, c) =>
                                            p.surahNumber != c.surahNumber ||
                                            p.playing != c.playing,
                                        builder: (context, audioState) {
                                          final audioCubit =
                                              context.read<AudioCubit>();
                                          final isThisSurahPlaying =
                                              audioState.playing &&
                                                  audioState.surahNumber ==
                                                      loaded.surah.number;
                                          return Wrap(
                                            spacing: AppSpacing.sm,
                                            runSpacing: AppSpacing.sm,
                                            children: [
                                              FilledButton.icon(
                                                onPressed: () {
                                                  if (isThisSurahPlaying) {
                                                    audioCubit.togglePlayback();
                                                  } else {
                                                    audioCubit.selectSurah(
                                                      loaded.surah.number,
                                                      surahName:
                                                          loaded.surah.name,
                                                      autoplay: true,
                                                    );
                                                  }
                                                },
                                                icon: Icon(
                                                  isThisSurahPlaying
                                                      ? Icons.pause_rounded
                                                      : Icons.play_arrow_rounded,
                                                ),
                                                label: Text(
                                                  isThisSurahPlaying
                                                      ? AppStrings.playerPause
                                                      : AppStrings
                                                          .playerListenSurah,
                                                ),
                                              ),
                                              OutlinedButton.icon(
                                                onPressed: () =>
                                                    showAudioPlayerSheet(
                                                  context,
                                                ),
                                                icon: const Icon(
                                                  Icons.tune_rounded,
                                                  size: 18,
                                                ),
                                                label: const Text(
                                                  AppStrings.playerTitle,
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (loaded.selectedItem case final selected?)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                    ),
                    child: SingleChildScrollView(
                      child: BlocBuilder<SavedAyahsCubit, SavedAyahsState>(
                        builder: (context, savedState) {
                          final key =
                              '${loaded.surah.number}:${selected.ayah.numberInSurah}';
                          final isSaved = savedState.containsKey(key);
                          return AyahActionBar(
                            surahName: loaded.surah.name,
                            ayahNumber: selected.ayah.numberInSurah,
                            isSaved: isSaved,
                            onTafsir: () => showTafsirSheet(
                              context,
                              surahNumber: loaded.surah.number,
                              ayahNumber: selected.ayah.numberInSurah,
                              surahName: loaded.surah.name,
                            ),
                            onToggleSave: () async {
                              final saved = await context
                                  .read<SavedAyahsCubit>()
                                  .toggle(
                                    SavedAyah(
                                      key: key,
                                      surah: loaded.surah.number,
                                      ayah: selected.ayah.numberInSurah,
                                      surahName: loaded.surah.name,
                                      text: selected.displayText,
                                    ),
                                  );
                              if (context.mounted) {
                                AppSnackBar.show(
                                  context,
                                  saved
                                      ? AppStrings.ayahSavedToast
                                      : AppStrings.ayahRemovedToast,
                                );
                              }
                            },
                            onCopy: () {
                              final txt = context
                                  .read<QuranReaderCubit>()
                                  .buildCopyAyahText(selected);
                              _copyText(context, txt);
                            },
                            onShare: () async {
                              final shareText = context
                                  .read<QuranReaderCubit>()
                                  .buildShareAyahText(selected);
                              await SharePlus.instance.share(
                                ShareParams(
                                  text: shareText,
                                  subject: AppStrings.shareAyahSubject,
                                ),
                              );
                            },
                            onBookmark: () async {
                              final msg = await context
                                  .read<QuranReaderCubit>()
                                  .saveBookmarkForSelected();
                              if (msg != null && context.mounted) {
                                AppSnackBar.show(context, msg);
                              }
                            },
                            onPlayFromHere: () => context
                                .read<AudioCubit>()
                                .playFromAyah(
                                  loaded.surah.number,
                                  selected.ayah.numberInSurah,
                                  surahName: loaded.surah.name,
                                ),
                            onClose: () => context
                                .read<QuranReaderCubit>()
                                .selectAyah(null),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
        };
      },
    );
  }
}

class _SurahReaderHeader extends StatelessWidget {
  const _SurahReaderHeader({
    required this.loaded,
    required this.onSelectSurah,
    required this.onCopySurah,
  });

  final QuranReaderLoaded loaded;
  final ValueChanged<int> onSelectSurah;
  final VoidCallback onCopySurah;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final surah = loaded.surah;

    final compactOutlinedStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      minimumSize: const Size(0, AppDimensions.minTapTarget),
    );
    final compactFilledStyle = FilledButton.styleFrom(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      minimumSize: const Size(0, AppDimensions.minTapTarget),
    );

    return SectionCard(
      useSmallShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppStrings.readerSectionLabel,
            style: textTheme.labelMedium?.copyWith(color: colors.goldDeep),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(surah.name, style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${surah.isMeccan ? AppStrings.filterMeccan : AppStrings.filterMedinan} · ${arNum(surah.numberOfAyahs)} آيات',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: compactOutlinedStyle,
                onPressed: surah.number > 1
                    ? () => onSelectSurah(surah.number - 1)
                    : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text(AppStrings.previousSurah),
              ),
              OutlinedButton.icon(
                style: compactOutlinedStyle,
                onPressed: surah.number < 114
                    ? () => onSelectSurah(surah.number + 1)
                    : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text(AppStrings.nextSurah),
              ),
              BlocBuilder<SurahIndexCubit, SurahIndexState>(
                builder: (context, indexState) {
                  final isFav = indexState is SurahIndexLoaded &&
                      indexState.favorites.contains(surah.number);
                  return IconButton.outlined(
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
                      isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFav ? colors.goldDeep : colors.muted,
                    ),
                  );
                },
              ),
              OutlinedButton.icon(
                style: compactOutlinedStyle,
                onPressed: () => showReaderSettingsSheet(
                  context,
                  readerCubit: context.read<QuranReaderCubit>(),
                ),
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text(AppStrings.readerSettings),
              ),
              OutlinedButton.icon(
                style: compactOutlinedStyle,
                onPressed: onCopySurah,
                icon: const Icon(Icons.copy_all_rounded, size: 18),
                label: const Text(AppStrings.copySurah),
              ),
              OutlinedButton.icon(
                style: compactOutlinedStyle,
                onPressed: () async {
                  final msg = await context
                      .read<QuranReaderCubit>()
                      .saveBookmarkForSelected();
                  if (msg != null && context.mounted) {
                    AppSnackBar.show(context, msg);
                  }
                },
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: const Text(AppStrings.saveBookmark),
              ),
              BlocBuilder<AudioCubit, AudioState>(
                buildWhen: (p, c) =>
                    p.surahNumber != c.surahNumber || p.playing != c.playing,
                builder: (context, audioState) {
                  final audioCubit = context.read<AudioCubit>();
                  final isThisPlaying = audioState.playing &&
                      audioState.surahNumber == surah.number;
                  return FilledButton.icon(
                    style: compactFilledStyle,
                    onPressed: () {
                      if (isThisPlaying) {
                        audioCubit.togglePlayback();
                      } else {
                        audioCubit.selectSurah(
                          surah.number,
                          surahName: surah.name,
                          autoplay: true,
                        );
                      }
                    },
                    icon: Icon(
                      isThisPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isThisPlaying
                          ? AppStrings.playerPause
                          : AppStrings.playerListenSurah,
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AyahRowCard extends StatelessWidget {
  const _AyahRowCard({
    required this.item,
    required this.fontSize,
    required this.isSelected,
    this.isPlayingAyah = false,
    required this.onTap,
  });

  final ReaderAyahItem item;
  final double fontSize;
  final bool isSelected;
  final bool isPlayingAyah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final highlighted = isSelected || isPlayingAyah;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'اختيار الآية ${arNum(item.ayah.numberInSurah)}',
      child: SectionCard(
        onTap: onTap,
        backgroundColor: highlighted ? colors.mushafAyahHighlight : colors.surface,
        borderColor: isPlayingAyah
            ? colors.gold
            : (isSelected ? colors.goldDeep : colors.line),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isPlayingAyah) ...[
              Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 16,
                    color: colors.goldDeep,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    AppStrings.playerPlayingNowBadge,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.goldDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${item.displayText} ',
                    style: WardTypography.quranBody(
                      colors,
                      fontSize: fontSize,
                    ),
                  ),
                  TextSpan(
                    text: '﴿${arNum(item.ayah.numberInSurah)}﴾',
                    style: WardTypography.quranBody(
                      colors,
                      fontSize: (fontSize * 0.78).clamp(16, 32),
                      color: colors.mushafAyahNumber,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.start,
            ),
            if (item.translationText != null &&
                item.translationText!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  item.translationText!,
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
