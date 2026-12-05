import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../data/shared_prefs_settings_repository.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Settings screen for theme mode (system/light/dark) and Quran font size.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const WardAppBar(
        title: AppStrings.settingsTitle,
        showThemeToggle: false,
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();

          return SingleChildScrollView(
            padding:
                const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
            child: PagePadding(
              child: MaxWidthContainer.reading(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            AppStrings.themeSectionTitle,
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.themeSectionSubtitle,
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              _ThemeChoiceChip(
                                label: AppStrings.themeSystem,
                                icon: Icons.brightness_auto_rounded,
                                selected: state.themeMode == ThemeMode.system,
                                onSelected: () async {
                                  await cubit.setThemeMode(ThemeMode.system);
                                  if (context.mounted) {
                                    AppSnackBar.show(
                                      context,
                                      AppStrings.themeChangedToast,
                                    );
                                  }
                                },
                              ),
                              _ThemeChoiceChip(
                                label: AppStrings.themeLight,
                                icon: Icons.light_mode_rounded,
                                selected: state.themeMode == ThemeMode.light,
                                onSelected: () async {
                                  await cubit.setThemeMode(ThemeMode.light);
                                  if (context.mounted) {
                                    AppSnackBar.show(
                                      context,
                                      AppStrings.themeChangedToast,
                                    );
                                  }
                                },
                              ),
                              _ThemeChoiceChip(
                                label: AppStrings.themeDark,
                                icon: Icons.dark_mode_rounded,
                                selected: state.themeMode == ThemeMode.dark,
                                onSelected: () async {
                                  await cubit.setThemeMode(ThemeMode.dark);
                                  if (context.mounted) {
                                    AppSnackBar.show(
                                      context,
                                      AppStrings.themeChangedToast,
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.quranFontSectionTitle,
                                  style: textTheme.titleLarge,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Chip(
                                label: Text(
                                  arNum(state.quranFontSize.round()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Slider(
                            value: state.quranFontSize,
                            min: SharedPrefsSettingsRepository.minQuranFontSize,
                            max: SharedPrefsSettingsRepository.maxQuranFontSize,
                            divisions: 11,
                            label: arNum(state.quranFontSize.round()),
                            onChanged: cubit.setQuranFontSize,
                          ),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            alignment: WrapAlignment.spaceBetween,
                            children: [
                              OutlinedButton.icon(
                                onPressed: cubit.decreaseQuranFont,
                                icon: const Icon(Icons.text_decrease_rounded),
                                label: const Text(AppStrings.decreaseFont),
                              ),
                              OutlinedButton.icon(
                                onPressed: cubit.increaseQuranFont,
                                icon: const Icon(Icons.text_increase_rounded),
                                label: const Text(AppStrings.increaseFont),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await cubit.resetQuranFont();
                                  if (context.mounted) {
                                    AppSnackBar.show(
                                      context,
                                      AppStrings.fontChangedToast,
                                    );
                                  }
                                },
                                child: const Text(AppStrings.resetFont),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            padding:
                                const EdgeInsetsDirectional.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: colors.surfaceAlt,
                              borderRadius: AppRadius.mediumAll,
                              border: Border.all(
                                color: colors.line,
                                width: AppDimensions.borderThin,
                              ),
                            ),
                            child: Text(
                              AppStrings.quranFontSample,
                              textAlign: TextAlign.center,
                              style: WardTypography.quranBody(
                                colors,
                                fontSize: state.quranFontSize,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionCard(
                        onTap: () => context.push(AppRoutes.designGallery),
                        child: Row(
                          children: [
                            Icon(Icons.palette_outlined, color: colors.goldDeep),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppStrings.openDesignGallery,
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    AppStrings.openDesignGalleryDesc,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colors.muted,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ThemeChoiceChip extends StatelessWidget {
  const _ThemeChoiceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 18,
        color: selected ? colors.heading : colors.muted,
      ),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }
}
