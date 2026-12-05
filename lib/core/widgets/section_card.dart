import 'package:flutter/material.dart';

import '../theme/ward_colors.dart';
import '../theme/ward_tokens.dart';

/// Ward card container matching the web app's elevated paper surfaces.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.xl),
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.useSmallShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool useSmallShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedBg = backgroundColor ?? colors.surface;
    final resolvedBorder = borderColor ?? colors.line;

    final decorated = Container(
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: AppRadius.largeAll,
        border: Border.all(
          color: resolvedBorder,
          width: AppDimensions.borderThin,
        ),
        boxShadow:
            useSmallShadow ? AppShadows.sm(colors) : AppShadows.medium(colors),
      ),
      child: Material(
        color: colors.transparent,
        borderRadius: AppRadius.largeAll,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: AppRadius.largeAll,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    return decorated;
  }
}
