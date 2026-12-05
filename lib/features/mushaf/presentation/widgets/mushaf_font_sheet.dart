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

/// Opens an adaptive bottom sheet / dialog to adjust and persist the Mushaf font size.
Future<void> showMushafFontSheet(BuildContext context) {
  return showAdaptiveSheet<void>(
    context: context,
    builder: (_) => const _MushafFontSheetBody(),
  );
}

class _MushafFontSheetBody extends StatelessWidget {
  const _MushafFontSheetBody();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.mushafFontSettings,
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.quranFontSectionTitle,
                      style: textTheme.titleMedium,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceAlt,
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(color: colors.gold),
                    ),
                    child: Text(
                      arNum(settings.mushafFontSize.round()),
                      style: textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
              Slider(
                value: settings.mushafFontSize.clamp(
                  SharedPrefsSettingsRepository.minMushafFontSize,
                  SharedPrefsSettingsRepository.maxMushafFontSize,
                ),
                min: SharedPrefsSettingsRepository.minMushafFontSize,
                max: SharedPrefsSettingsRepository.maxMushafFontSize,
                divisions: (SharedPrefsSettingsRepository.maxMushafFontSize -
                        SharedPrefsSettingsRepository.minMushafFontSize)
                    .round(),
                label: arNum(settings.mushafFontSize.round()),
                onChanged: (value) =>
                    context.read<SettingsCubit>().setMushafFontSize(value),
              ),
              Container(
                padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colors.mushafPageTop, colors.mushafPageBottom],
                  ),
                  borderRadius: AppRadius.mediumAll,
                  border: Border.all(color: colors.mushafPageBorder),
                ),
                child: Text(
                  AppStrings.mushafFontPreviewSample,
                  textAlign: TextAlign.center,
                  style: WardTypography.mushafBody(
                    colors,
                    fontSize: settings.mushafFontSize,
                  ).copyWith(height: 1.9),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
