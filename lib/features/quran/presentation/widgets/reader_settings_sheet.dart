import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/adaptive_sheet.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../settings/data/shared_prefs_settings_repository.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../settings/presentation/cubit/settings_state.dart';
import '../cubit/quran_reader_cubit.dart';
import '../cubit/quran_reader_state.dart';

/// Opens an adaptive sheet/dialog for Quran font size slider, auto-tafsir toggle,
/// and translation edition selector.
Future<void> showReaderSettingsSheet(
  BuildContext context, {
  required QuranReaderCubit readerCubit,
}) {
  return showAdaptiveSheet<void>(
    context: context,
    builder: (sheetContext) {
      return BlocProvider<QuranReaderCubit>.value(
        value: readerCubit,
        child: const _ReaderSettingsBody(),
      );
    },
  );
}

class _ReaderSettingsBody extends StatelessWidget {
  const _ReaderSettingsBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.readerSettings,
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
          const SizedBox(height: AppSpacing.md),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              final settingsCubit = context.read<SettingsCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          AppStrings.quranFontSectionTitle,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      Chip(label: Text(arNum(settings.quranFontSize.round()))),
                    ],
                  ),
                  Slider(
                    value: settings.quranFontSize,
                    min: SharedPrefsSettingsRepository.minQuranFontSize,
                    max: SharedPrefsSettingsRepository.maxQuranFontSize,
                    divisions: 11,
                    label: arNum(settings.quranFontSize.round()),
                    onChanged: settingsCubit.setQuranFontSize,
                  ),
                  Container(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceAlt,
                      borderRadius: AppRadius.mediumAll,
                      border: Border.all(color: colors.line),
                    ),
                    child: Text(
                      AppStrings.quranFontSample,
                      textAlign: TextAlign.center,
                      style: WardTypography.quranBody(
                        colors,
                        fontSize: settings.quranFontSize,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          BlocBuilder<QuranReaderCubit, QuranReaderState>(
            builder: (context, readerState) {
              if (readerState is! QuranReaderLoaded) {
                return const SizedBox.shrink();
              }
              final readerCubit = context.read<QuranReaderCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsetsDirectional.zero,
                    title: const Text(AppStrings.showTafsirToggle),
                    value: readerState.showTafsirOnTap,
                    onChanged: readerCubit.setShowTafsirOnTap,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.translationLabel,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: const Text(AppStrings.translationNone),
                        selected: readerState.translationEdition.isEmpty,
                        onSelected: (_) =>
                            readerCubit.setTranslationEdition(''),
                      ),
                      ChoiceChip(
                        label: const Text(AppStrings.translationEnSahih),
                        selected:
                            readerState.translationEdition == 'en.sahih',
                        onSelected: (_) =>
                            readerCubit.setTranslationEdition('en.sahih'),
                      ),
                      ChoiceChip(
                        label: const Text(AppStrings.translationFrHamidullah),
                        selected:
                            readerState.translationEdition == 'fr.hamidullah',
                        onSelected: (_) =>
                            readerCubit.setTranslationEdition('fr.hamidullah'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
