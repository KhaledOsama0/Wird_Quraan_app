import 'package:flutter/material.dart';

import '../theme/ward_colors.dart';
import '../theme/ward_tokens.dart';
import 'window_size.dart';

/// Descriptor for a top-level destination in [AdaptiveScaffold].
@immutable
class AdaptiveDestination {
  const AdaptiveDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.semanticsLabel,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String semanticsLabel;
}

/// Shared top-level scaffold adapting between:
/// - Bottom [NavigationBar] on [WindowSize.compact]
/// - Collapsed [NavigationRail] on [WindowSize.medium]
/// - Extended [NavigationRail] on [WindowSize.expanded]
///
/// Supports an optional [miniPlayer] positioned above the bottom bar on compact
/// and inside the content area on medium/expanded, while preserving edge-to-edge padding.
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.miniPlayer,
    this.railHeader,
  });

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? miniPlayer;
  final Widget? railHeader;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ResponsiveBuilder(
      builder: (context, screen) {
        if (screen.isCompact) {
          return Scaffold(
            appBar: appBar,
            body: Column(
              children: [
                Expanded(child: body),
                if (miniPlayer != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.sm,
                    ),
                    child: miniPlayer,
                  ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(
                    color: colors.line,
                    width: AppDimensions.borderThin,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: [
                  for (final dest in destinations)
                    NavigationDestination(
                      icon: Semantics(
                        label: dest.semanticsLabel,
                        child: Icon(dest.icon),
                      ),
                      selectedIcon: Semantics(
                        label: dest.semanticsLabel,
                        child: Icon(dest.selectedIcon),
                      ),
                      label: dest.label,
                      tooltip: dest.semanticsLabel,
                    ),
                ],
              ),
            ),
          );
        }

        final isExtended = screen.isExpanded;
        final topInset = MediaQuery.paddingOf(context).top;

        return Scaffold(
          appBar: appBar,
          body: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: BorderDirectional(
                    end: BorderSide(
                      color: colors.line,
                      width: AppDimensions.borderThin,
                    ),
                  ),
                ),
                child: Stack(
                  children: [
                    SafeArea(
                      top: appBar == null,
                      bottom: true,
                      right: Directionality.of(context) == TextDirection.rtl,
                      left: Directionality.of(context) == TextDirection.ltr,
                      child: LayoutBuilder(
                        builder: (context, railConstraints) {
                          return SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: railConstraints.maxHeight.isFinite
                                    ? railConstraints.maxHeight
                                    : 0,
                              ),
                              child: IntrinsicHeight(
                                child: NavigationRail(
                                  extended: isExtended,
                                  selectedIndex: selectedIndex,
                                  onDestinationSelected: onDestinationSelected,
                                  leading: railHeader,
                                  labelType: isExtended
                                      ? NavigationRailLabelType.none
                                      : NavigationRailLabelType.all,
                                  destinations: [
                                    for (final dest in destinations)
                                      NavigationRailDestination(
                                        icon: Semantics(
                                          label: dest.semanticsLabel,
                                          child: Icon(dest.icon),
                                        ),
                                        selectedIcon: Semantics(
                                          label: dest.semanticsLabel,
                                          child: Icon(dest.selectedIcon),
                                        ),
                                        label: Text(dest.label),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (appBar == null && topInset > 0)
                      PositionedDirectional(
                        top: 0,
                        start: 0,
                        end: 0,
                        height: topInset,
                        child: ColoredBox(color: colors.appBarBg),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: body),
                    if (miniPlayer != null)
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            screen.horizontalGutter,
                            AppSpacing.sm,
                            screen.horizontalGutter,
                            AppSpacing.md,
                          ),
                          child: MaxWidthContainer.dashboard(
                            child: miniPlayer!,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
