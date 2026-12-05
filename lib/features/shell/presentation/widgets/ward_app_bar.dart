import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/ward_colors.dart';
import '../../../../core/theme/ward_tokens.dart';
import '../../../../features/settings/presentation/cubit/settings_cubit.dart';

/// Shared Ward top app bar matching `.site-header` in `reference_web/style.css`.
class WardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WardAppBar({
    super.key,
    required this.title,
    this.showBrandEmblem = false,
    this.showThemeToggle = true,
    this.extraActions = const [],
  });

  final String title;
  final bool showBrandEmblem;
  final bool showThemeToggle;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final platformBrightness = MediaQuery.platformBrightnessOf(context);

    return AppBar(
      titleSpacing: AppSpacing.lg,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showBrandEmblem) ...[
            Container(
              width: AppSpacing.xxl,
              height: AppSpacing.xxl,
              decoration: BoxDecoration(
                color: colors.forest2,
                borderRadius: AppRadius.smallAll,
                border: Border.all(
                  color: colors.gold.withValues(alpha: 0.45),
                  width: AppDimensions.borderThin,
                ),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: colors.goldLight,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Tooltip(
              message: title,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      actions: [
        ...extraActions,
        if (showThemeToggle)
          Semantics(
            button: true,
            label: AppStrings.toggleThemeSemantic,
            child: IconButton(
              tooltip: AppStrings.toggleThemeSemantic,
              onPressed: () {
                context
                    .read<SettingsCubit>()
                    .cycleThemeMode(platformBrightness);
              },
              icon: Icon(
                colors.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: colors.goldLight,
              ),
            ),
          ),
      ],
    );
  }
}
