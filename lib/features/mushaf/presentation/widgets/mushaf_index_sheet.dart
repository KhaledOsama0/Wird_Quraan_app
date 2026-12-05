import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/adaptive_sheet.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/utils/arabic_text_utils.dart';
import '../../../quran/domain/models/surah.dart';
import '../../../quran/presentation/cubit/surah_index_cubit.dart';
import '../../../quran/presentation/cubit/surah_index_state.dart';
import '../../domain/mushaf_metadata.dart';
import '../cubit/mushaf_cubit.dart';

enum _MushafIndexTab { page, surah, juz }

/// Opens an adaptive bottom sheet / dialog to jump to a Mushaf page (`1..604`),
/// a searchable Surah start page, or one of the 30 Juzs.
Future<void> showMushafIndexSheet(
  BuildContext context, {
  required MushafCubit mushafCubit,
}) {
  return showAdaptiveSheet<void>(
    context: context,
    builder: (sheetContext) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<MushafCubit>.value(value: mushafCubit),
          BlocProvider<SurahIndexCubit>.value(
            value: context.read<SurahIndexCubit>(),
          ),
        ],
        child: const _MushafIndexSheetBody(),
      );
    },
  );
}

class _MushafIndexSheetBody extends StatefulWidget {
  const _MushafIndexSheetBody();

  @override
  State<_MushafIndexSheetBody> createState() => _MushafIndexSheetBodyState();
}

class _MushafIndexSheetBodyState extends State<_MushafIndexSheetBody> {
  _MushafIndexTab _tab = _MushafIndexTab.surah;
  late final TextEditingController _pageController;
  final TextEditingController _surahSearchController = TextEditingController();
  String? _pageError;
  String _surahQuery = '';

  @override
  void initState() {
    super.initState();
    final currentPage = context.read<MushafCubit>().state.currentPage;
    _pageController = TextEditingController(text: '$currentPage');
  }

  @override
  void dispose() {
    _pageController.dispose();
    _surahSearchController.dispose();
    super.dispose();
  }

  void _submitPage() {
    final normalized = ArabicTextUtils.normalize(_pageController.text);
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed < 1 || parsed > MushafMetadata.totalPages) {
      setState(() => _pageError = AppStrings.mushafInvalidPage);
      return;
    }
    context.read<MushafCubit>().goToPage(parsed);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.mushafIndexTitle,
                  style: textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: AppStrings.closeLabel,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<_MushafIndexTab>(
            segments: const [
              ButtonSegment(
                value: _MushafIndexTab.page,
                label: Text(AppStrings.mushafTabPage),
                icon: Icon(Icons.tag_rounded, size: 18),
              ),
              ButtonSegment(
                value: _MushafIndexTab.surah,
                label: Text(AppStrings.mushafTabSurah),
                icon: Icon(Icons.menu_book_rounded, size: 18),
              ),
              ButtonSegment(
                value: _MushafIndexTab.juz,
                label: Text(AppStrings.mushafTabJuz),
                icon: Icon(Icons.grid_view_rounded, size: 18),
              ),
            ],
            selected: {_tab},
            onSelectionChanged: (sel) {
              setState(() => _tab = sel.first);
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Flexible(
            child: switch (_tab) {
              _MushafIndexTab.page => _buildPagePicker(),
              _MushafIndexTab.surah => _buildSurahList(),
              _MushafIndexTab.juz => _buildJuzList(),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPagePicker() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _pageController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.go,
            decoration: InputDecoration(
              labelText: AppStrings.mushafPageInputLabel,
              errorText: _pageError,
              prefixIcon: const Icon(Icons.find_in_page_rounded),
            ),
            onSubmitted: (_) => _submitPage(),
            onChanged: (_) {
              if (_pageError != null) {
                setState(() => _pageError = null);
              }
            },
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _submitPage,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text(AppStrings.mushafGoAction),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahList() {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<SurahIndexCubit, SurahIndexState>(
      builder: (context, state) {
        final List<Surah> surahs = state is SurahIndexLoaded
            ? state.allSurahs
            : List.generate(
                114,
                (i) => Surah(
                  number: i + 1,
                  name: 'سورة ${arNum(i + 1)}',
                  englishName: 'Surah ${i + 1}',
                  englishNameTranslation: '',
                  numberOfAyahs: 0,
                  revelationType: '',
                ),
              );

        final q = ArabicTextUtils.normalize(_surahQuery);
        final filtered = surahs.where((s) {
          if (q.isEmpty) return true;
          return ArabicTextUtils.normalize(
            '${s.name} ${s.englishName} ${s.number}',
          ).contains(q);
        }).toList(growable: false);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _surahSearchController,
              decoration: InputDecoration(
                hintText: AppStrings.searchSurahHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _surahQuery.isNotEmpty
                    ? IconButton(
                        tooltip: AppStrings.closeLabel,
                        onPressed: () {
                          _surahSearchController.clear();
                          setState(() => _surahQuery = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _surahQuery = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Text(
                        AppStrings.noMatchingSurah,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: colors.line,
                      ),
                      itemBuilder: (context, index) {
                        final surah = filtered[index];
                        final startPage =
                            MushafMetadata.startPageForSurah(surah.number);
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.surfaceAlt,
                            foregroundColor: colors.goldDeep,
                            child: Text(
                              arNum(surah.number),
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.goldDeep,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(surah.name, style: textTheme.titleMedium),
                          subtitle: surah.numberOfAyahs > 0
                              ? Text('${arNum(surah.numberOfAyahs)} آية')
                              : null,
                          trailing: Text(
                            'ص ${arNum(startPage)}',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.goldDeep,
                            ),
                          ),
                          onTap: () {
                            context
                                .read<MushafCubit>()
                                .jumpToSurah(surah.number);
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildJuzList() {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return ListView.separated(
      shrinkWrap: true,
      itemCount: MushafMetadata.totalJuzs,
      separatorBuilder: (_, _) => Divider(height: 1, color: colors.line),
      itemBuilder: (context, index) {
        final juz = index + 1;
        final startPage = MushafMetadata.startPageForJuz(juz);
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: colors.surfaceAlt,
            foregroundColor: colors.goldDeep,
            child: Text(
              arNum(juz),
              style: textTheme.labelMedium?.copyWith(
                color: colors.goldDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            '${AppStrings.mushafJuzLabelPrefix} ${arNum(juz)}',
            style: textTheme.titleMedium,
          ),
          trailing: Text(
            'ص ${arNum(startPage)}',
            style: textTheme.labelLarge?.copyWith(color: colors.goldDeep),
          ),
          onTap: () {
            context.read<MushafCubit>().jumpToJuz(juz);
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}
