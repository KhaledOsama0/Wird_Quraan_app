import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../audio/presentation/cubit/audio_cubit.dart';
import '../../../audio/presentation/cubit/audio_state.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran/presentation/cubit/saved_ayahs_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_cubit.dart';
import '../../../quran/presentation/widgets/ayah_action_bar.dart';
import '../../../quran/presentation/widgets/tafsir_sheet.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../domain/mushaf_metadata.dart';
import '../cubit/mushaf_cubit.dart';
import '../cubit/mushaf_state.dart';
import '../widgets/mushaf_font_sheet.dart';
import '../widgets/mushaf_index_sheet.dart';
import '../widgets/mushaf_page_card.dart';

/// 604-page RTL Uthmani Mushaf reader screen.
class MushafScreen extends StatelessWidget {
  const MushafScreen({
    super.key,
    this.initialPage,
    this.focusSurah,
    this.focusAyah,
  });

  final int? initialPage;
  final int? focusSurah;
  final int? focusAyah;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MushafCubit>(
      create: (_) => MushafCubit(
        quranRepository: getIt<QuranRepository>(),
        prefsService: getIt<PrefsService>(),
        onPrefsChanged: getIt.isRegistered<SurahIndexCubit>()
            ? () => getIt<SurahIndexCubit>().refreshPrefs()
            : null,
      )..init(
          initialPage: initialPage,
          focusSurah: focusSurah,
          focusAyah: focusAyah,
        ),
      child: const _MushafView(),
    );
  }
}

class _MushafView extends StatefulWidget {
  const _MushafView();

  @override
  State<_MushafView> createState() => _MushafViewState();
}

class _MushafViewState extends State<_MushafView> {
  late final PageController _pageController;
  int _lastJumpToken = 0;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<MushafCubit>();
    _lastJumpToken = cubit.state.jumpToken;
    _pageController = PageController(
      initialPage: (cubit.state.currentPage - 1)
          .clamp(0, MushafMetadata.totalPages - 1),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController(int targetPage) {
    if (!_pageController.hasClients) return;
    final targetIndex =
        (targetPage - 1).clamp(0, MushafMetadata.totalPages - 1);
    final currentIdx = _pageController.page?.round() ?? targetIndex;
    if (currentIdx == targetIndex) return;
    if ((currentIdx - targetIndex).abs() <= 2) {
      _pageController.animateToPage(
        targetIndex,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _pageController.jumpToPage(targetIndex);
    }
  }

  Future<void> _copyText(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      AppSnackBar.show(context, AppStrings.copiedToast);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MushafCubit, MushafState>(
      listenWhen: (prev, curr) => prev.jumpToken != curr.jumpToken,
      listener: (context, state) {
        if (state.jumpToken != _lastJumpToken) {
          _lastJumpToken = state.jumpToken;
          _syncPageController(state.currentPage);
        }
      },
      builder: (context, state) {
        final mushafCubit = context.read<MushafCubit>();
        final selected = state.selectedAyah;

        return Scaffold(
          appBar: state.focusMode
              ? null
              : WardAppBar(
                  title: AppStrings.destMushaf,
                  extraActions: [
                    Semantics(
                      button: true,
                      label: AppStrings.mushafFontSettings,
                      child: IconButton(
                        tooltip: AppStrings.mushafFontSettings,
                        onPressed: () => showMushafFontSheet(context),
                        icon: const Icon(Icons.format_size_rounded),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: AppStrings.mushafIndexTitle,
                      child: IconButton(
                        tooltip: AppStrings.mushafIndexTitle,
                        onPressed: () => showMushafIndexSheet(
                          context,
                          mushafCubit: mushafCubit,
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: AppStrings.mushafFocusModeOn,
                      child: IconButton(
                        tooltip: AppStrings.mushafFocusModeOn,
                        onPressed: mushafCubit.toggleFocusMode,
                        icon: const Icon(Icons.fullscreen_rounded),
                      ),
                    ),
                  ],
                ),
          body: SafeArea(
            top: state.focusMode,
            bottom: false,
            child: LayoutBuilder(
              builder: (context, bodyConstraints) {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                if (state.focusMode)
                  _FocusToolbar(
                    currentPage: state.currentPage,
                    onExitFocus: mushafCubit.toggleFocusMode,
                    onOpenIndex: () => showMushafIndexSheet(
                      context,
                      mushafCubit: mushafCubit,
                    ),
                  )
                else
                  _MushafToolbar(
                    currentPage: state.currentPage,
                    hasBookmark: state.bookmark != null,
                    onPrevPage: state.currentPage > 1
                        ? () => mushafCubit.goToPage(state.currentPage - 1)
                        : null,
                    onNextPage: state.currentPage < MushafMetadata.totalPages
                        ? () => mushafCubit.goToPage(state.currentPage + 1)
                        : null,
                    onOpenIndex: () => showMushafIndexSheet(
                      context,
                      mushafCubit: mushafCubit,
                    ),
                    onGoToBookmark: () async {
                      final ok = await mushafCubit.goToBookmark();
                      if (!ok && context.mounted) {
                        AppSnackBar.show(
                          context,
                          AppStrings.mushafNoBookmarkYet,
                        );
                      }
                    },
                  ),
                Expanded(
                  child: BlocConsumer<AudioCubit, AudioState>(
                    listenWhen: (prev, curr) =>
                        curr.playing &&
                        curr.currentAyah != null &&
                        prev.currentAyah != curr.currentAyah,
                    listener: (context, audioState) {
                      final pageData = state.pageData(state.currentPage);
                      final targetAyah = audioState.currentAyah;
                      if (pageData == null ||
                          targetAyah == null ||
                          pageData.ayahs.isEmpty) {
                        return;
                      }
                      final lastAyah = pageData.ayahs.last;
                      if (lastAyah.surahNumber == audioState.surahNumber &&
                          lastAyah.numberInSurah == targetAyah - 1 &&
                          state.currentPage < MushafMetadata.totalPages) {
                        mushafCubit.goToPage(state.currentPage + 1);
                      }
                    },
                    buildWhen: (prev, curr) {
                      final prevActive =
                          prev.playing || prev.position > Duration.zero;
                      final currActive =
                          curr.playing || curr.position > Duration.zero;
                      return prevActive != currActive ||
                          prev.surahNumber != curr.surahNumber ||
                          prev.currentAyah != curr.currentAyah;
                    },
                    builder: (context, audioState) {
                      final playingActive = audioState.playing ||
                          audioState.position > Duration.zero;
                      return BlocBuilder<SettingsCubit, SettingsState>(
                        builder: (context, settings) {
                          return PageView.builder(
                            controller: _pageController,
                            itemCount: MushafMetadata.totalPages,
                            onPageChanged: (index) =>
                                mushafCubit.onPageChanged(index + 1),
                            itemBuilder: (context, index) {
                              final pageNumber = index + 1;
                              return MushafPageCard(
                                pageNumber: pageNumber,
                                pageData: state.pageData(pageNumber),
                                isLoading: state.isLoadingPage(pageNumber),
                                errorMessage: state.errorForPage(pageNumber),
                                fontSize: settings.mushafFontSize,
                                focusMode: state.focusMode,
                                selectedAyah: state.selectedAyah,
                                bookmark: state.bookmark,
                                playingSurah:
                                    playingActive ? audioState.surahNumber : null,
                                playingAyah:
                                    playingActive ? audioState.currentAyah : null,
                                onSelectAyah: (ayah) => mushafCubit.selectAyah(
                                  ayah,
                                  pageNumber: pageNumber,
                                ),
                                onRetry: () => mushafCubit.retryPage(pageNumber),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
                    if (selected != null)
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        bottom: 0,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: bodyConstraints.maxHeight * 0.55,
                          ),
                          child: SingleChildScrollView(
                            child: BlocBuilder<SavedAyahsCubit, SavedAyahsState>(
                              builder: (context, savedState) {
                                final key = '${selected.surah}:${selected.ayah}';
                                final isSaved = savedState.containsKey(key);
                                return AyahActionBar(
                                  surahName: selected.surahName,
                                  ayahNumber: selected.ayah,
                                  isSaved: isSaved,
                                  onTafsir: () => showTafsirSheet(
                                    context,
                                    surahNumber: selected.surah,
                                    ayahNumber: selected.ayah,
                                    surahName: selected.surahName,
                                  ),
                                  onToggleSave: () async {
                                    final saved = await context
                                        .read<SavedAyahsCubit>()
                                        .toggle(
                                          SavedAyah(
                                            key: key,
                                            surah: selected.surah,
                                            ayah: selected.ayah,
                                            surahName: selected.surahName,
                                            text: selected.text,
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
                                  onCopy: () => _copyText(
                                    context,
                                    mushafCubit.buildCopyAyahText(selected),
                                  ),
                                  onShare: () async {
                                    await SharePlus.instance.share(
                                      ShareParams(
                                        text: mushafCubit
                                            .buildShareAyahText(selected),
                                        subject: AppStrings.shareAyahSubject,
                                      ),
                                    );
                                  },
                                  onBookmark: () async {
                                    final msg = await mushafCubit
                                        .saveBookmarkForSelected();
                                    if (msg != null && context.mounted) {
                                      AppSnackBar.show(context, msg);
                                    }
                                  },
                                  onPlayFromHere: () =>
                                      context.read<AudioCubit>().playFromAyah(
                                            selected.surah,
                                            selected.ayah,
                                            surahName: selected.surahName,
                                          ),
                                  onClose: mushafCubit.clearSelection,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _MushafToolbar extends StatelessWidget {
  const _MushafToolbar({
    required this.currentPage,
    required this.hasBookmark,
    required this.onPrevPage,
    required this.onNextPage,
    required this.onOpenIndex,
    required this.onGoToBookmark,
  });

  final int currentPage;
  final bool hasBookmark;
  final VoidCallback? onPrevPage;
  final VoidCallback? onNextPage;
  final VoidCallback onOpenIndex;
  final VoidCallback onGoToBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compactStyle = OutlinedButton.styleFrom(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      minimumSize: const Size(AppDimensions.minTapTarget, AppDimensions.minTapTarget),
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Center(
        child: Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton.outlined(
              tooltip: AppStrings.mushafPrevPage,
              onPressed: onPrevPage,
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
            OutlinedButton.icon(
              style: compactStyle,
              onPressed: onOpenIndex,
              icon: const Icon(Icons.expand_more_rounded, size: 18),
              label: Text(
                '${AppStrings.mushafPagePrefix} ${arNum(currentPage)} / ${arNum(MushafMetadata.totalPages)}',
              ),
            ),
            IconButton.outlined(
              tooltip: AppStrings.mushafNextPage,
              onPressed: onNextPage,
              icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
            Tooltip(
              message: AppStrings.mushafGoToBookmark,
              child: OutlinedButton.icon(
                style: compactStyle,
                onPressed: onGoToBookmark,
                icon: Icon(
                  hasBookmark
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 18,
                  color: hasBookmark ? colors.goldDeep : null,
                ),
                label: const Text(AppStrings.mushafBookmarkShort),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusToolbar extends StatelessWidget {
  const _FocusToolbar({
    required this.currentPage,
    required this.onExitFocus,
    required this.onOpenIndex,
  });

  final int currentPage;
  final VoidCallback onExitFocus;
  final VoidCallback onOpenIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: onOpenIndex,
            icon: const Icon(Icons.menu_book_rounded, size: 16),
            label: Text(
              '${AppStrings.mushafPagePrefix} ${arNum(currentPage)} / ${arNum(MushafMetadata.totalPages)}',
            ),
          ),
          OutlinedButton.icon(
            onPressed: onExitFocus,
            icon: const Icon(Icons.fullscreen_exit_rounded, size: 16),
            label: const Text(AppStrings.mushafFocusModeOff),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.goldDeep,
            ),
          ),
        ],
      ),
    );
  }
}
