import 'package:campus_flow/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// Material 3 screen width categories used for responsive layouts.
enum AppScreenSize { compact, medium, expanded }

/// Convenience breakpoint helpers on [BuildContext].
extension ResponsiveContextExtension on BuildContext {
  AppScreenSize get screenSize {
    final width = MediaQuery.sizeOf(this).width;
    if (width < AppBreakpoints.compactMaxWidth) return AppScreenSize.compact;
    if (width < AppBreakpoints.mediumMaxWidth) return AppScreenSize.medium;
    return AppScreenSize.expanded;
  }

  bool get isCompact => screenSize == AppScreenSize.compact;
  bool get isMedium => screenSize == AppScreenSize.medium;
  bool get isExpanded => screenSize == AppScreenSize.expanded;
}

/// Renders layout variants for compact, medium, and expanded screen widths.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });

  final WidgetBuilder compact;
  final WidgetBuilder? medium;
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppBreakpoints.mediumMaxWidth) {
          return (expanded ?? medium ?? compact)(context);
        }
        if (constraints.maxWidth >= AppBreakpoints.compactMaxWidth) {
          return (medium ?? compact)(context);
        }
        return compact(context);
      },
    );
  }
}

/// Destination metadata for [AppNavigationShell].
class AppNavDestination {
  const AppNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Adaptive Material 3 navigation shell:
/// - Compact (<600px): bottom [NavigationBar]
/// - Medium (600-959px): collapsed [NavigationRail]
/// - Expanded (>=960px): extended [NavigationRail]
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    super.key,
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final List<AppNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final screenSize = width < AppBreakpoints.compactMaxWidth
            ? AppScreenSize.compact
            : (width < AppBreakpoints.mediumMaxWidth
                  ? AppScreenSize.medium
                  : AppScreenSize.expanded);
        final useRail = screenSize != AppScreenSize.compact;
        final extendRail = screenSize == AppScreenSize.expanded;

        final constrainedBody = Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: body,
          ),
        );

        if (!useRail) {
          return Scaffold(
            appBar: AppBar(title: Text(title), actions: actions),
            body: SafeArea(child: constrainedBody),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: [
                for (final dest in destinations)
                  NavigationDestination(
                    icon: Icon(dest.icon),
                    selectedIcon: Icon(dest.selectedIcon),
                    label: dest.label,
                  ),
              ],
            ),
            floatingActionButton: floatingActionButton,
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(title), actions: actions),
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  extended: extendRail,
                  onDestinationSelected: onDestinationSelected,
                  labelType: extendRail
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  destinations: [
                    for (final dest in destinations)
                      NavigationRailDestination(
                        icon: Icon(dest.icon),
                        selectedIcon: Icon(dest.selectedIcon),
                        label: Text(dest.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: constrainedBody),
              ],
            ),
          ),
          floatingActionButton: floatingActionButton,
        );
      },
    );
  }
}
