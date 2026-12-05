import 'package:flutter/material.dart';

import '../theme/ward_tokens.dart';

/// Material 3 window size classes by logical pixel width.
enum WindowSize {
  compact,
  medium,
  expanded;

  static WindowSize fromWidth(double width) {
    if (width < 600) return WindowSize.compact;
    if (width < 840) return WindowSize.medium;
    return WindowSize.expanded;
  }
}

/// Screen layout metadata derived from [MediaQuery.sizeOf] or constraints.
@immutable
class ScreenInfo {
  const ScreenInfo({
    required this.size,
    required this.windowSize,
    required this.orientation,
  });

  factory ScreenInfo.of(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final orientation = mediaSize.width >= mediaSize.height
        ? Orientation.landscape
        : Orientation.portrait;
    return ScreenInfo(
      size: mediaSize,
      windowSize: WindowSize.fromWidth(mediaSize.width),
      orientation: orientation,
    );
  }

  factory ScreenInfo.fromConstraints(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    final h = constraints.maxHeight.isFinite ? constraints.maxHeight : w;
    return ScreenInfo(
      size: Size(w, h),
      windowSize: WindowSize.fromWidth(w),
      orientation: w >= h ? Orientation.landscape : Orientation.portrait,
    );
  }

  final Size size;
  final WindowSize windowSize;
  final Orientation orientation;

  bool get isCompact => windowSize == WindowSize.compact;
  bool get isMedium => windowSize == WindowSize.medium;
  bool get isExpanded => windowSize == WindowSize.expanded;
  bool get isLandscape => orientation == Orientation.landscape;

  double get horizontalGutter => switch (windowSize) {
        WindowSize.compact => AppSpacing.lg,
        WindowSize.medium => AppSpacing.xl,
        WindowSize.expanded => AppSpacing.xxl,
      };

  EdgeInsetsDirectional get pagePadding =>
      EdgeInsetsDirectional.symmetric(horizontal: horizontalGutter);
}

extension ScreenContextExtension on BuildContext {
  ScreenInfo get screen => ScreenInfo.of(this);
}

/// Rebuilds from actual layout constraints (supports split screen and foldables).
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.builder,
  });

  final Widget Function(BuildContext context, ScreenInfo screen) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return builder(context, ScreenInfo.fromConstraints(constraints));
      },
    );
  }
}

/// Applies responsive horizontal gutter (`16`, `24`, `32`) and optional vertical padding.
class PagePadding extends StatelessWidget {
  const PagePadding({
    super.key,
    required this.child,
    this.vertical = 0,
  });

  final Widget child;
  final double vertical;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, screen) {
        return Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: screen.horizontalGutter,
            vertical: vertical,
          ),
          child: child,
        );
      },
    );
  }
}

/// Centers content within a maximum logical width (`720` reading, `1100` dashboards).
class MaxWidthContainer extends StatelessWidget {
  const MaxWidthContainer({
    super.key,
    required this.child,
    this.maxWidth = AppDimensions.maxDashboardWidth,
    this.alignment = AlignmentDirectional.topCenter,
  });

  const MaxWidthContainer.reading({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.topCenter,
  }) : maxWidth = AppDimensions.maxReadingWidth;

  const MaxWidthContainer.dashboard({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.topCenter,
  }) : maxWidth = AppDimensions.maxDashboardWidth;

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
