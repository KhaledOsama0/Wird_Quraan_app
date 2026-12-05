import 'package:flutter/material.dart';

import '../theme/ward_tokens.dart';
import 'window_size.dart';

/// Responsive card grid targeting 1 column on compact, 2 on medium, 3 on expanded
/// via [SliverGridDelegateWithMaxCrossAxisExtent] or intrinsic column wrap.
class ResponsiveCardGrid extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.children,
    this.spacing = AppSpacing.lg,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final windowSize = WindowSize.fromWidth(width);
        final columns = switch (windowSize) {
          WindowSize.compact => 1,
          WindowSize.medium => 2,
          WindowSize.expanded => 3,
        };
        final itemWidth = (width - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(
                width: itemWidth > 0 ? itemWidth : width,
                child: child,
              ),
          ],
        );
      },
    );
  }

  /// Provides a [SliverGridDelegateWithMaxCrossAxisExtent] aligned with
  /// 1/2/3 columns across compact/medium/expanded breakpoints.
  static SliverGridDelegateWithMaxCrossAxisExtent sliverDelegate({
    required double availableWidth,
    double spacing = AppSpacing.lg,
    double childAspectRatio = 1.6,
  }) {
    final windowSize = WindowSize.fromWidth(availableWidth);
    final maxExtent = switch (windowSize) {
      WindowSize.compact => availableWidth,
      WindowSize.medium => (availableWidth - spacing) / 2,
      WindowSize.expanded => (availableWidth - spacing * 2) / 3,
    };
    return SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: maxExtent.clamp(220.0, 1200.0),
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childAspectRatio: childAspectRatio,
    );
  }
}
