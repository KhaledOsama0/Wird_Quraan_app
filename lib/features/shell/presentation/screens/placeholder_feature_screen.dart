import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/responsive/window_size.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../core/theme/ward_typography.dart';
import '../../../../core/widgets/section_card.dart';
import '../widgets/ward_app_bar.dart';

/// Clean placeholder screen for features scheduled in later tasks.
class PlaceholderFeatureScreen extends StatelessWidget {
  const PlaceholderFeatureScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.showBrandEmblem = false,
    this.includeAppBar = true,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool showBrandEmblem;
  final bool includeAppBar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final content = SafeArea(
      top: !includeAppBar,
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xl),
        child: PagePadding(
          child: MaxWidthContainer.reading(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionCard(
                  useSmallShadow: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            width: AppDimensions.minTapTarget,
                            height: AppDimensions.minTapTarget,
                            decoration: BoxDecoration(
                              color: colors.surfaceAlt,
                              borderRadius: AppRadius.mediumAll,
                              border: Border.all(
                                color: colors.goldDeep,
                                width: AppDimensions.borderThin,
                              ),
                            ),
                            child: Icon(icon, color: colors.goldDeep),
                          ),
                          Chip(
                            label: const Text(AppStrings.placeholderBadge),
                            avatar: Icon(
                              Icons.construction_rounded,
                              size: 16,
                              color: colors.goldDeep,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(title, style: textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        subtitle,
                        style: textTheme.bodyLarge?.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        AppStrings.placeholderNote,
                        style:
                            textTheme.bodyMedium?.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionCard(
                  backgroundColor: colors.surfaceAlt,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.quranFontSample,
                        textAlign: TextAlign.center,
                        style: WardTypography.quranBody(
                          colors,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        AppStrings.quranFontRef,
                        textAlign: TextAlign.center,
                        style: textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!includeAppBar) return content;

    return Scaffold(
      appBar: WardAppBar(
        title: title,
        showBrandEmblem: showBrandEmblem,
      ),
      body: content,
    );
  }
}
