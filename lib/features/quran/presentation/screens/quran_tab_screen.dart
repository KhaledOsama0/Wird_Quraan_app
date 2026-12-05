import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/quran_reader_cubit.dart';
import '../cubit/surah_index_cubit.dart';
import '../cubit/surah_index_state.dart';
import '../widgets/quran_reader_pane.dart';
import '../widgets/surah_index_pane.dart';

/// Top-level Quran tab:
/// - On [WindowSize.expanded]: master-detail (Surah index beside Reader).
/// - On [WindowSize.compact] & [WindowSize.medium]: Surah index pushing Reader.
class QuranTabScreen extends StatefulWidget {
  const QuranTabScreen({super.key});

  @override
  State<QuranTabScreen> createState() => _QuranTabScreenState();
}

class _QuranTabScreenState extends State<QuranTabScreen> {
  late final QuranReaderCubit _masterDetailReaderCubit;
  bool _masterDetailInitialized = false;

  @override
  void initState() {
    super.initState();
    _masterDetailReaderCubit = QuranReaderCubit(
      quranRepository: getIt<QuranRepository>(),
      prefsService: getIt<PrefsService>(),
      onPrefsChanged: () => getIt<SurahIndexCubit>().refreshPrefs(),
    );
  }

  @override
  void dispose() {
    _masterDetailReaderCubit.close();
    super.dispose();
  }

  void _ensureMasterDetailLoaded(SurahIndexState indexState) {
    if (_masterDetailInitialized) return;
    _masterDetailInitialized = true;
    final initialSurah = indexState is SurahIndexLoaded
        ? indexState.selectedSurahNumber
        : (getIt<PrefsService>().getLastRead()?.surah ?? 1);
    _masterDetailReaderCubit.loadSurah(initialSurah, scrollToSaved: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: WardAppBar(
        title: AppStrings.navQuran,
        extraActions: [
          Semantics(
            button: true,
            label: AppStrings.searchQuranCta,
            child: IconButton(
              tooltip: AppStrings.searchQuranCta,
              onPressed: () => context.push(AppRoutes.quranSearch),
              icon: const Icon(Icons.manage_search_rounded),
            ),
          ),
        ],
      ),
      body: ResponsiveBuilder(
        builder: (context, screen) {
          if (!screen.isExpanded) {
            return MaxWidthContainer.dashboard(
              child: SurahIndexPane(
                onOpenSearch: () => context.push(AppRoutes.quranSearch),
                onOpenSurah: (surahNumber, {int? targetAyah}) {
                  context.read<SurahIndexCubit>().selectSurah(surahNumber);
                  context.push(
                    AppRoutes.quranReaderLocation(
                      surahNumber,
                      ayah: targetAyah,
                    ),
                  );
                },
              ),
            );
          }

          return BlocBuilder<SurahIndexCubit, SurahIndexState>(
            builder: (context, indexState) {
              _ensureMasterDetailLoaded(indexState);
              return BlocProvider<QuranReaderCubit>.value(
                value: _masterDetailReaderCubit,
                child: Row(
                  children: [
                    SizedBox(
                      width: 380,
                      child: SurahIndexPane(
                        highlightSelected: true,
                        onOpenSearch: () => context.push(AppRoutes.quranSearch),
                        onOpenSurah: (surahNumber, {int? targetAyah}) {
                          context
                              .read<SurahIndexCubit>()
                              .selectSurah(surahNumber);
                          _masterDetailReaderCubit.loadSurah(
                            surahNumber,
                            targetAyah: targetAyah,
                            scrollToSaved: true,
                          );
                        },
                      ),
                    ),
                    VerticalDivider(width: 1, color: colors.line),
                    Expanded(
                      child: QuranReaderPane(
                        onSelectSurah: (surahNumber) {
                          context
                              .read<SurahIndexCubit>()
                              .selectSurah(surahNumber);
                          _masterDetailReaderCubit.loadSurah(
                            surahNumber,
                            scrollToSaved: false,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
