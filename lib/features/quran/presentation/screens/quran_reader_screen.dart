import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../domain/repositories/quran_repository.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../cubit/quran_reader_cubit.dart';
import '../cubit/quran_reader_state.dart';
import '../cubit/surah_index_cubit.dart';
import '../widgets/quran_reader_pane.dart';

/// Standalone Quran Surah Reader screen for compact/medium navigation,
/// search jumps, saved-ayah jumps, and `/more/reading`.
class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({
    super.key,
    required this.surahNumber,
    this.targetAyah,
  });

  final int surahNumber;
  final int? targetAyah;

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late final QuranReaderCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = QuranReaderCubit(
      quranRepository: getIt<QuranRepository>(),
      prefsService: getIt<PrefsService>(),
      onPrefsChanged: () => getIt<SurahIndexCubit>().refreshPrefs(),
    )..loadSurah(
        widget.surahNumber,
        targetAyah: widget.targetAyah,
        scrollToSaved: true,
      );
  }

  @override
  void didUpdateWidget(covariant QuranReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surahNumber != widget.surahNumber ||
        oldWidget.targetAyah != widget.targetAyah) {
      _cubit.loadSurah(
        widget.surahNumber,
        targetAyah: widget.targetAyah,
        scrollToSaved: true,
      );
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QuranReaderCubit>.value(
      value: _cubit,
      child: BlocBuilder<QuranReaderCubit, QuranReaderState>(
        builder: (context, state) {
          final title = state is QuranReaderLoaded
              ? state.surah.name
              : AppStrings.destReading;
          return Scaffold(
            appBar: WardAppBar(title: title),
            body: QuranReaderPane(
              onSelectSurah: (nextSurah) {
                context.read<SurahIndexCubit>().selectSurah(nextSurah);
                _cubit.loadSurah(nextSurah, scrollToSaved: false);
              },
            ),
          );
        },
      ),
    );
  }
}
