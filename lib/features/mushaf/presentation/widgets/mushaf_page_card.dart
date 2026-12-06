import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/storage/prefs_models.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../quran/domain/models/ayah.dart';
import '../../../quran/domain/models/mushaf_page.dart';
import '../../domain/mushaf_metadata.dart';
import '../cubit/mushaf_state.dart';

/// Faithfully renders one Mushaf page (`1..604`) matching `.mushaf-page-frame`
/// and `.mushaf-page` in `reference_web/style.css`.
class MushafPageCard extends StatelessWidget {
  const MushafPageCard({
    super.key,
    required this.pageNumber,
    required this.pageData,
    required this.isLoading,
    required this.errorMessage,
    required this.fontSize,
    required this.focusMode,
    required this.selectedAyah,
    required this.bookmark,
    this.playingSurah,
    this.playingAyah,
    required this.onSelectAyah,
    required this.onRetry,
  });

  final int pageNumber;
  final MushafPage? pageData;
  final bool isLoading;
  final String? errorMessage;
  final double fontSize;
  final bool focusMode;
  final MushafSelectedAyah? selectedAyah;
  final ReadingBookmark? bookmark;
  final int? playingSurah;
  final int? playingAyah;
  final ValueChanged<Ayah> onSelectAyah;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final maxWidth = focusMode ? 960.0 : 780.0;

    final juzNumber = (pageData != null && pageData!.juz > 0)
        ? pageData!.juz
        : MushafMetadata.juzForPage(pageNumber);
    final surahTitle = pageData?.firstSurahName;
    final topMeta = (surahTitle != null && surahTitle.isNotEmpty)
        ? '${AppStrings.mushafJuzLabelPrefix} ${arNum(juzNumber)} · $surahTitle'
        : '${AppStrings.mushafJuzLabelPrefix} ${arNum(juzNumber)}';

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.mushafFrameBg,
              borderRadius: AppRadius.mediumAll,
              border: Border.all(
                color: colors.mushafFrameBorder,
                width: AppDimensions.borderMedium,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.shadowLargeColor.withValues(alpha: 0.14),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top metadata header (Juz + Surah name / Page number)
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          topMeta,
                          style: textTheme.labelLarge?.copyWith(
                            color: colors.mushafHeaderText,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${AppStrings.mushafPagePrefix} ${arNum(pageNumber)}',
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.mushafHeaderText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Inner Mushaf parchment container + inset ring
                Container(
                  constraints: const BoxConstraints(minHeight: 380),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [colors.mushafPageTop, colors.mushafPageBottom],
                    ),
                    borderRadius: AppRadius.smallAll,
                    border: Border.all(color: colors.mushafPageBorder),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.small - 1),
                      border: Border.all(
                        color: colors.mushafPageInsetRing,
                        width: 4,
                      ),
                    ),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xl,
                    ),
                    child: _buildPageContent(context),
                  ),
                ),
                // Bottom ornamental circular page badge
                Container(
                  margin: const EdgeInsetsDirectional.only(top: AppSpacing.md),
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: colors.mushafSurahHeadingBorder),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 36,
                      ),
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.mushafPageBadgeBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.gold,
                          width: AppDimensions.borderMedium,
                        ),
                      ),
                        child: Center(
                          widthFactor: 1,
                          heightFactor: 1,
                          child: Text(
                            arNum(pageNumber),
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.mushafHeaderText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (selectedAyah == null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.mushafSelectAyahPrompt,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
      ],
    ),
  );
  }

  Widget _buildPageContent(BuildContext context) {
    if (pageData != null && pageData!.ayahs.isNotEmpty) {
      final groups = _groupBySurah(pageData!.ayahs);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _SurahHeadingBanner(title: groups[i].surahName),
            const SizedBox(height: AppSpacing.sm),
            _ClickableAyahFlow(
              ayahs: groups[i].ayahs,
              fontSize: fontSize,
              pageNumber: pageNumber,
              selectedAyah: selectedAyah,
              bookmark: bookmark,
              playingSurah: playingSurah,
              playingAyah: playingAyah,
              onSelectAyah: onSelectAyah,
            ),
          ],
        ],
      );
    }

    if (errorMessage != null) {
      return AppError(
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    if (isLoading || pageData == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xxl),
          child: AppLoading(message: AppStrings.mushafLoadingPage),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  List<_MushafSurahBlock> _groupBySurah(List<Ayah> ayahs) {
    final blocks = <_MushafSurahBlock>[];
    int? prevSurah;
    for (final ayah in ayahs) {
      final sNum = ayah.surahNumber ?? 0;
      final sName = ayah.surahName ?? 'سورة ${arNum(sNum)}';
      if (prevSurah != sNum || blocks.isEmpty) {
        blocks.add(_MushafSurahBlock(surahNumber: sNum, surahName: sName));
        prevSurah = sNum;
      }
      blocks.last.ayahs.add(ayah);
    }
    return blocks;
  }
}

class _MushafSurahBlock {
  _MushafSurahBlock({
    required this.surahNumber,
    required this.surahName,
  });

  final int surahNumber;
  final String surahName;
  final List<Ayah> ayahs = [];
}

class _SurahHeadingBanner extends StatelessWidget {
  const _SurahHeadingBanner({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: AppRadius.smallAll,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colors.transparent,
              colors.gold.withValues(alpha: 0.14),
              colors.transparent,
            ],
          ),
          border: Border.symmetric(
            horizontal: BorderSide(
              color: colors.mushafSurahHeadingBorder,
              width: AppDimensions.borderMedium,
            ),
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: WardTypography.mushafBody(
            colors,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: colors.mushafSurahHeading,
          ).copyWith(height: 1.5),
        ),
      ),
    );
  }
}

class _ClickableAyahFlow extends StatefulWidget {
  const _ClickableAyahFlow({
    required this.ayahs,
    required this.fontSize,
    required this.pageNumber,
    required this.selectedAyah,
    required this.bookmark,
    this.playingSurah,
    this.playingAyah,
    required this.onSelectAyah,
  });

  final List<Ayah> ayahs;
  final double fontSize;
  final int pageNumber;
  final MushafSelectedAyah? selectedAyah;
  final ReadingBookmark? bookmark;
  final int? playingSurah;
  final int? playingAyah;
  final ValueChanged<Ayah> onSelectAyah;

  @override
  State<_ClickableAyahFlow> createState() => _ClickableAyahFlowState();
}

class _ClickableAyahFlowState extends State<_ClickableAyahFlow> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final colors = context.colors;
    final baseStyle = WardTypography.mushafBody(
      colors,
      fontSize: widget.fontSize,
    ).copyWith(height: 2.3);
    final markerStyle = WardTypography.mushafBody(
      colors,
      fontSize: (widget.fontSize * 0.72).clamp(14.0, 28.0),
      color: colors.mushafAyahNumber,
    ).copyWith(height: 1.6);

    final spans = <InlineSpan>[];
    for (var i = 0; i < widget.ayahs.length; i++) {
      final ayah = widget.ayahs[i];
      final surahNum = ayah.surahNumber ?? 0;
      final isSelected = widget.selectedAyah != null &&
          widget.selectedAyah!.page == widget.pageNumber &&
          widget.selectedAyah!.surah == surahNum &&
          widget.selectedAyah!.ayah == ayah.numberInSurah;
      final isBookmarked = widget.bookmark != null &&
          widget.bookmark!.page == widget.pageNumber &&
          widget.bookmark!.surah == surahNum &&
          widget.bookmark!.ayah == ayah.numberInSurah;
      final isPlaying = widget.playingSurah == surahNum &&
          widget.playingAyah == ayah.numberInSurah;

      final highlightColor = isPlaying
          ? colors.gold.withValues(alpha: 0.32)
          : (isSelected
              ? colors.mushafAyahHighlight
              : (isBookmarked ? colors.gold.withValues(alpha: 0.16) : null));

      final recognizer = TapGestureRecognizer()
        ..onTap = () => widget.onSelectAyah(ayah);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: '${ayah.text} ',
          recognizer: recognizer,
          style: baseStyle.copyWith(backgroundColor: highlightColor),
          semanticsLabel:
              '${ayah.surahName ?? ''} الآية ${arNum(ayah.numberInSurah)} — ${ayah.text}',
        ),
      );
      spans.add(
        TextSpan(
          text: isBookmarked
              ? '﴿${arNum(ayah.numberInSurah)} ★﴾ '
              : '﴿${arNum(ayah.numberInSurah)}﴾ ',
          recognizer: recognizer,
          style: markerStyle.copyWith(
            backgroundColor: highlightColor,
            fontWeight: isBookmarked ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      );
    }

    return Text.rich(
      TextSpan(children: spans, style: baseStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    );
  }
}
