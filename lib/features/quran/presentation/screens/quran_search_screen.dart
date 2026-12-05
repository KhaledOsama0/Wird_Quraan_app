import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../../core/widgets/app_empty.dart';
import '../../../../core/widgets/app_error.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/section_card.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/quran_search_cubit.dart';

/// Full Quran text search screen with highlighted Arabic matches and jump-to-ayah.
class QuranSearchScreen extends StatefulWidget {
  const QuranSearchScreen({
    super.key,
    this.cubit,
  });

  final QuranSearchCubit? cubit;

  @override
  State<QuranSearchScreen> createState() => _QuranSearchScreenState();
}

class _QuranSearchScreenState extends State<QuranSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  late final QuranSearchCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    _ownsCubit = widget.cubit == null;
    _cubit = widget.cubit ??
        QuranSearchCubit(quranRepository: getIt<QuranRepository>());
  }

  @override
  void dispose() {
    _controller.dispose();
    if (_ownsCubit) _cubit.close();
    super.dispose();
  }

  void _runSearch() {
    _cubit.search(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocProvider<QuranSearchCubit>.value(
      value: _cubit,
      child: Scaffold(
        appBar: const WardAppBar(title: AppStrings.searchQuranCta),
        body: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.lg),
          child: PagePadding(
            child: MaxWidthContainer.reading(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _runSearch(),
                          decoration: const InputDecoration(
                            hintText: AppStrings.searchQuranHint,
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton(
                        onPressed: _runSearch,
                        child: const Text(AppStrings.searchButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: BlocBuilder<QuranSearchCubit, QuranSearchState>(
                      builder: (context, state) {
                        return switch (state) {
                          QuranSearchInitial() => const AppEmpty(
                              title: AppStrings.searchQuranCta,
                              message: AppStrings.searchIdleMessage,
                              icon: Icons.manage_search_rounded,
                            ),
                          QuranSearchTooShort() => const AppEmpty(
                              title: AppStrings.searchQuranCta,
                              message: AppStrings.searchMinChars,
                              icon: Icons.short_text_rounded,
                            ),
                          QuranSearchLoading() => const AppLoading(
                              message: AppStrings.searchingQuran,
                            ),
                          QuranSearchError(:final message) => AppError(
                              message: message,
                              onRetry: _runSearch,
                            ),
                          QuranSearchLoaded(:final matches)
                              when matches.isEmpty =>
                            const AppEmpty(
                              title: AppStrings.emptyTitle,
                              message: AppStrings.searchNoResults,
                              icon: Icons.search_off_rounded,
                            ),
                          QuranSearchLoaded(:final query, :final matches) =>
                            ListView.separated(
                              itemCount: matches.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (context, index) {
                                final match = matches[index];
                                return SectionCard(
                                  onTap: () {
                                    context.push(
                                      AppRoutes.quranReaderLocation(
                                        match.surahNumber,
                                        ayah: match.numberInSurah,
                                      ),
                                    );
                                  },
                                  padding: const EdgeInsetsDirectional.all(
                                    AppSpacing.lg,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _HighlightedArabicText(
                                        text: match.text,
                                        query: query,
                                        baseStyle: WardTypography.quranBody(
                                          colors,
                                          fontSize: 22,
                                        ),
                                        highlightBg:
                                            colors.mushafAyahHighlight,
                                        highlightColor: colors.heading,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        '${match.surahName} · الآية ${arNum(match.numberInSurah)}',
                                        style: textTheme.labelMedium?.copyWith(
                                          color: colors.goldDeep,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                        };
                      },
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

class _HighlightedArabicText extends StatelessWidget {
  const _HighlightedArabicText({
    required this.text,
    required this.query,
    required this.baseStyle,
    required this.highlightBg,
    required this.highlightColor,
  });

  final String text;
  final String query;
  final TextStyle baseStyle;
  final Color highlightBg;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    final normQuery = ArabicTextUtils.normalize(query);
    if (normQuery.isEmpty) {
      return Text(text, style: baseStyle);
    }

    // Split by words and highlight words that overlap with normalized query tokens.
    final queryTokens =
        normQuery.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toSet();
    final words = text.split(' ');
    final spans = <InlineSpan>[];

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final normWord = ArabicTextUtils.normalize(word);
      final isMatch = normWord.contains(normQuery) ||
          queryTokens.any((t) => normWord.contains(t));
      spans.add(
        TextSpan(
          text: i < words.length - 1 ? '$word ' : word,
          style: isMatch
              ? baseStyle.copyWith(
                  backgroundColor: highlightBg,
                  color: highlightColor,
                  fontWeight: FontWeight.w700,
                )
              : baseStyle,
        ),
      );
    }

    return Text.rich(TextSpan(children: spans));
  }
}
