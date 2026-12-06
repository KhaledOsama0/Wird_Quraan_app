import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/utils/arabic_numbers.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../audio/presentation/cubit/audio_cubit.dart';
import '../../../quran/domain/models/reciter.dart';
import '../../../shell/presentation/widgets/ward_app_bar.dart';
import '../../data/shared_prefs_settings_repository.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Complete Settings screen: theme, Quran & Mushaf font sizes, default reciter,
/// tafsir/translation toggles, Prayer & Adhan shortcut, privacy policy, and app version.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _showPrivacySheet(BuildContext context) {
    final c = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) {
        return Container(
          decoration: BoxDecoration(
            color: c.paper,
            borderRadius: const BorderRadiusDirectional.vertical(
              top: Radius.circular(AppRadius.large),
            ),
          ),
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewPaddingOf(sheetCtx).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.gold,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.settingsPrivacyTitle,
                        style: textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.closeLabel,
                      onPressed: () => Navigator.of(sheetCtx).pop(),
                      icon: Icon(Icons.close_rounded, color: c.heading),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.privacyNoDataHeading,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.privacyNoDataBody,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.privacyLocationHeading,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.privacyLocationBody,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.privacySourcesHeading,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _SourceLinkChip(
                      label: 'AlQuran Cloud API',
                      url: 'https://alquran.cloud/api',
                    ),
                    _SourceLinkChip(
                      label: 'MP3Quran API',
                      url: 'https://www.mp3quran.net/ar/api',
                    ),
                    _SourceLinkChip(
                      label: 'AlAdhan API',
                      url: 'https://aladhan.com/prayer-times-api',
                    ),
                    _SourceLinkChip(
                      label: 'Sunnah.com',
                      url: 'https://sunnah.com',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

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
                    // 1. Theme mode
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

                    // 2. Quran reader font size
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
                    const SizedBox(height: AppSpacing.lg),

                    // 3. Mushaf font size
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  AppStrings.settingsMushafFontTitle,
                                  style: textTheme.titleLarge,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Chip(
                                label: Text(
                                  arNum(state.mushafFontSize.round()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Slider(
                            value: state.mushafFontSize,
                            min: SharedPrefsSettingsRepository.minMushafFontSize,
                            max: SharedPrefsSettingsRepository.maxMushafFontSize,
                            divisions: 19,
                            label: arNum(state.mushafFontSize.round()),
                            onChanged: cubit.setMushafFontSize,
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              onPressed: cubit.resetMushafFont,
                              child: const Text(AppStrings.resetFont),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 4. Reciter default + Tafsir + Translation preferences
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            key: ValueKey('reciter_${state.defaultReciter}'),
                            initialValue: Reciter.byId(state.defaultReciter).id,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: AppStrings.settingsReciterDefaultTitle,
                            ),
                            items: Reciter.all
                                .map(
                                  (r) => DropdownMenuItem<String>(
                                    value: r.id,
                                    child: Text(
                                      r.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (id) async {
                              if (id == null) return;
                              await cubit.setDefaultReciter(id);
                              if (getIt.isRegistered<AudioCubit>() &&
                                  context.mounted) {
                                await context
                                    .read<AudioCubit>()
                                    .changeReciter(id);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          DropdownButtonFormField<String>(
                            key: ValueKey(
                              'translation_${state.translationEdition}',
                            ),
                            initialValue: const ['', 'en.sahih', 'fr.hamidullah']
                                    .contains(state.translationEdition)
                                ? state.translationEdition
                                : '',
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: AppStrings.settingsTranslationLabel,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: '',
                                child: Text('بدون ترجمة'),
                              ),
                              DropdownMenuItem(
                                value: 'en.sahih',
                                child: Text('English — Sahih International'),
                              ),
                              DropdownMenuItem(
                                value: 'fr.hamidullah',
                                child: Text('Français — Hamidullah'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) cubit.setTranslationEdition(v);
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          InkWell(
                            borderRadius: AppRadius.smallAll,
                            onTap: () => cubit.setShowTafsir(!state.showTafsir),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.xs,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      AppStrings.settingsShowTafsirLabel,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Switch.adaptive(
                                    value: state.showTafsir,
                                    onChanged: cubit.setShowTafsir,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // 5. Prayer & Adhan settings entry
                    SectionCard(
                      onTap: () => context.go(AppRoutes.prayer),
                      child: Row(
                        children: [
                          Icon(Icons.mosque_rounded, color: colors.goldDeep),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.settingsPrayerEntryTitle,
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  AppStrings.settingsPrayerEntryDesc,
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
                    const SizedBox(height: AppSpacing.md),

                    // 6. Privacy policy & sources
                    SectionCard(
                      onTap: () => _showPrivacySheet(context),
                      child: Row(
                        children: [
                          Icon(
                            Icons.privacy_tip_outlined,
                            color: colors.goldDeep,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.settingsPrivacyTitle,
                                  style: textTheme.titleMedium,
                                ),
                                Text(
                                  AppStrings.settingsPrivacyDesc,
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
                    const SizedBox(height: AppSpacing.md),

                    // 7. App version
                    SectionCard(
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded,
                              color: colors.goldDeep),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.settingsVersionTitle,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppStrings.settingsVersionValue,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (kDebugMode) ...[
                      const SizedBox(height: AppSpacing.md),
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

class _SourceLinkChip extends StatelessWidget {
  const _SourceLinkChip({
    required this.label,
    required this.url,
  });

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.open_in_new_rounded, size: 16),
      label: Text(label),
      onPressed: () {
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      },
    );
  }
}
