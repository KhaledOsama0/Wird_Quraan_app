import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/responsive/adaptive_sheet.dart';
import '../../../core/responsive/responsive_grid.dart';
import '../../../core/responsive/window_size.dart';
import '../../../core/theme/ward_colors.dart';
import '../../../core/theme/ward_tokens.dart';
import '../../../core/theme/ward_typography.dart';
import '../../../core/utils/arabic_numbers.dart';
import '../../../core/widgets/app_empty.dart';
import '../../../core/widgets/app_error.dart';
import '../../../core/widgets/app_loading.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/section_card.dart';
import '../../shell/presentation/widgets/ward_app_bar.dart';

/// Debug-only gallery showcasing every token, typography scale, Mushaf surface,
/// shared core widget, and interactive Material 3 component override.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  bool _switchValue = true;
  double _sliderValue = 29;
  int _selectedChip = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final swatches = [
      ('paper', colors.paper, colors.ink),
      ('surface', colors.surface, colors.ink),
      ('surfaceAlt', colors.surfaceAlt, colors.ink),
      ('heading', colors.heading, colors.paper),
      ('ink', colors.ink, colors.paper),
      ('muted', colors.muted, colors.surface),
      ('forest', colors.forest, colors.goldLight),
      ('forest2', colors.forest2, colors.goldLight),
      ('forest3', colors.forest3, colors.appBarFg),
      ('gold', colors.gold, colors.forest),
      ('goldDeep', colors.goldDeep, colors.paper),
      ('goldLight', colors.goldLight, colors.forest),
      ('success', colors.success, colors.onSuccess),
      ('warning', colors.warning, colors.onWarning),
      ('error', colors.error, colors.onError),
    ];

    return Scaffold(
      appBar: const WardAppBar(title: AppStrings.designGalleryTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
        child: PagePadding(
          child: MaxWidthContainer.dashboard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppStrings.galleryColorsTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final swatch in swatches)
                      Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: swatch.$2,
                          borderRadius: AppRadius.smallAll,
                          border: Border.all(
                            color: colors.line,
                            width: AppDimensions.borderThin,
                          ),
                        ),
                        child: Text(
                          swatch.$1,
                          style: textTheme.labelMedium?.copyWith(
                            color: swatch.$3,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.galleryMushafTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.mushafFrameBg,
                    borderRadius: AppRadius.mediumAll,
                    border: Border.all(
                      color: colors.mushafFrameBorder,
                      width: AppDimensions.borderMedium,
                    ),
                    boxShadow: AppShadows.medium(colors),
                  ),
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.topCenter,
                        end: AlignmentDirectional.bottomCenter,
                        colors: [colors.mushafPageTop, colors.mushafPageBottom],
                      ),
                      borderRadius: AppRadius.smallAll,
                      border: Border.all(
                        color: colors.mushafPageBorder,
                        width: AppDimensions.borderThin,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            border: Border.symmetric(
                              horizontal: BorderSide(
                                color: colors.mushafSurahHeadingBorder,
                                width: AppDimensions.borderMedium,
                              ),
                            ),
                          ),
                          child: Text(
                            'سُورَةُ الفَاتِحَةِ',
                            textAlign: TextAlign.center,
                            style: WardTypography.mushafBody(
                              colors,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: colors.mushafSurahHeading,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ',
                                style: WardTypography.mushafBody(
                                  colors,
                                  fontSize: 24,
                                ),
                              ),
                              TextSpan(
                                text: '﴿${arNum(1)}﴾',
                                style: WardTypography.mushafBody(
                                  colors,
                                  fontSize: 18,
                                  color: colors.mushafAyahNumber,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.galleryTypographyTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('عرض كبير · Cairo ExtraBold',
                          style: textTheme.displaySmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text('عنوان رئيسي · Cairo Bold',
                          style: textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text('عنوان فرعي · Cairo Bold',
                          style: textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'نص عربي مريح للقراءة بارتفاع سطر ١٫٨ لتجربة هادئة وواضحة.',
                        style: textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('وصف ثانوي · Cairo Regular',
                          style: textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.galleryControlsTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const TextField(
                        decoration: InputDecoration(
                          hintText: AppStrings.gallerySampleInputHint,
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton(
                            onPressed: () => AppSnackBar.show(
                              context,
                              AppStrings.gallerySampleSnackBar,
                            ),
                            child: const Text(AppStrings.gallerySampleButton),
                          ),
                          OutlinedButton(
                            onPressed: () {
                              showAdaptiveSheet<void>(
                                context: context,
                                builder: (sheetContext) => Padding(
                                  padding: const EdgeInsetsDirectional.all(
                                    AppSpacing.xl,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        AppStrings.galleryShowSheet,
                                        style: Theme.of(sheetContext)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      const SizedBox(height: AppSpacing.md),
                                      Text(
                                        AppStrings.placeholderNote,
                                        style: Theme.of(sheetContext)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.of(sheetContext).pop(),
                                        child:
                                            const Text(AppStrings.closeLabel),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            child: const Text(AppStrings.galleryShowSheet),
                          ),
                          TextButton(
                            onPressed: () => AppSnackBar.show(
                              context,
                              AppStrings.gallerySampleSnackBar,
                            ),
                            child: const Text(AppStrings.galleryShowSnackBar),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ChoiceChip(
                            label: const Text('الكل'),
                            selected: _selectedChip == 0,
                            onSelected: (_) =>
                                setState(() => _selectedChip = 0),
                          ),
                          ChoiceChip(
                            label: const Text('مكية'),
                            selected: _selectedChip == 1,
                            onSelected: (_) =>
                                setState(() => _selectedChip = 1),
                          ),
                          Switch(
                            value: _switchValue,
                            onChanged: (v) => setState(() => _switchValue = v),
                          ),
                        ],
                      ),
                      Slider(
                        value: _sliderValue,
                        min: 20,
                        max: 42,
                        onChanged: (v) => setState(() => _sliderValue = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  AppStrings.galleryStatesTitle,
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                ResponsiveCardGrid(
                  children: [
                    const SectionCard(child: AppLoading()),
                    AppError(
                      message: AppStrings.errorDefault,
                      onRetry: () {},
                    ),
                    const AppEmpty(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
