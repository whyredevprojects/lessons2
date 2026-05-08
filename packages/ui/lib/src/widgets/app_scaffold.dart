import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;
  final int currentNavIndex;
  final ValueChanged<int> onNavIndexChanged;
  final void Function(int index)? onNavLongPress;
  final void Function(int index)? onBreadcrumbTapped;
  final Widget? bottomBar;
  final List<Widget>? appBarActions;

  const AppScaffold({
    super.key,
    required this.body,
    this.breadcrumbs = const [],
    required this.currentNavIndex,
    required this.onNavIndexChanged,
    this.onNavLongPress,
    this.onBreadcrumbTapped,
    this.bottomBar,
    this.appBarActions,
  });

  static const _railItems = [
    (
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    (
      icon: Icon(Icons.trending_up_outlined),
      selectedIcon: Icon(Icons.trending_up),
      label: 'Progress',
    ),
    (
      icon: Icon(Icons.favorite_outline),
      selectedIcon: Icon(Icons.favorite),
      label: 'Favorites',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenSize = screenSizeOf(context);
    final isCompact = screenSize == ScreenSize.compact;

    final appBar = AppBar(
      title: (isCompact && breadcrumbs.isNotEmpty)
          ? null
          : const Text('Lectures'),
      actions: appBarActions,
      bottom: (isCompact && breadcrumbs.isNotEmpty)
          ? PreferredSize(
              preferredSize: const Size.fromHeight(40),
              child: _BreadcrumbBar(
                breadcrumbs: breadcrumbs,
                onTapped: onBreadcrumbTapped,
              ),
            )
          : null,
    );

    final contentColumn = Column(
      children: [
        if (!isCompact && breadcrumbs.isNotEmpty)
          _BreadcrumbBar(
            breadcrumbs: breadcrumbs,
            onTapped: onBreadcrumbTapped,
          ),
        Expanded(child: body),
        if (bottomBar != null) bottomBar!,
      ],
    );

    if (isCompact) {
      return Scaffold(
        appBar: appBar,
        body: contentColumn,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentNavIndex,
          onDestinationSelected: onNavIndexChanged,
          destinations: [
            GestureDetector(
              onLongPress: () => onNavLongPress?.call(0),
              child: const NavigationDestination(
                key: TestKeys.navHome,
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
            ),
            GestureDetector(
              onLongPress: () => onNavLongPress?.call(1),
              child: const NavigationDestination(
                key: TestKeys.navProgress,
                icon: Icon(Icons.trending_up_outlined),
                selectedIcon: Icon(Icons.trending_up),
                label: 'Progress',
              ),
            ),
            GestureDetector(
              onLongPress: () => onNavLongPress?.call(2),
              child: const NavigationDestination(
                key: TestKeys.navFavorites,
                icon: Icon(Icons.favorite_outline),
                selectedIcon: Icon(Icons.favorite),
                label: 'Favorites',
              ),
            ),
          ],
        ),
      );
    }

    // Medium / Expanded — NavigationRail beside content
    return Scaffold(
      appBar: appBar,
      body: Row(
        children: [
          NavigationRail(
            extended: screenSize == ScreenSize.expanded,
            minExtendedWidth: 180,
            selectedIndex: currentNavIndex,
            onDestinationSelected: onNavIndexChanged,
            destinations: [
              for (var i = 0; i < _railItems.length; i++)
                NavigationRailDestination(
                  icon: GestureDetector(
                    onLongPress: () => onNavLongPress?.call(i),
                    child: _railItems[i].icon,
                  ),
                  selectedIcon: GestureDetector(
                    onLongPress: () => onNavLongPress?.call(i),
                    child: _railItems[i].selectedIcon,
                  ),
                  label: Text(_railItems[i].label),
                ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: contentColumn),
        ],
      ),
    );
  }
}

class _BreadcrumbBar extends StatelessWidget {
  final List<NavigationCrumb> breadcrumbs;
  final void Function(int index)? onTapped;

  const _BreadcrumbBar({required this.breadcrumbs, this.onTapped});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: breadcrumbs.length,
        separatorBuilder: (_, __) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_right, size: 18),
        ),
        itemBuilder: (context, index) {
          final crumb = breadcrumbs[index];
          final isCurrent = index == breadcrumbs.length - 1;
          return GestureDetector(
            key: TestKeys.breadcrumbItem(index),
            onTap: isCurrent ? null : () => onTapped?.call(index),
            child: Center(
              child: Text(
                crumb.target.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isCurrent
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.primary,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

@Preview(name: 'AppScaffold - home tab')
Widget previewAppScaffoldHome() => AppScaffold(
  body: const Center(child: Text('Home content')),
  currentNavIndex: 0,
  onNavIndexChanged: (_) {},
);

@Preview(name: 'AppScaffold - progress tab')
Widget previewAppScaffoldProgress() => AppScaffold(
  body: const Center(child: Text('Progress content')),
  currentNavIndex: 1,
  onNavIndexChanged: (_) {},
);

@Preview(name: 'AppScaffold - favorites tab')
Widget previewAppScaffoldFavorites() => AppScaffold(
  body: const Center(child: Text('Favorites content')),
  currentNavIndex: 2,
  onNavIndexChanged: (_) {},
);

@Preview(name: 'AppScaffold - with breadcrumbs')
Widget previewAppScaffoldBreadcrumbs() => AppScaffold(
  body: const Center(child: Text('Lecture content')),
  currentNavIndex: 0,
  onNavIndexChanged: (_) {},
  breadcrumbs: const [
    NavigationCrumb(
      target: NavigationChild.subTag(
        NavigationTag(id: 'torah', title: 'Torah Study'),
      ),
    ),
    NavigationCrumb(
      target: NavigationChild.subTag(
        NavigationTag(id: 'genesis', title: 'Genesis'),
      ),
    ),
  ],
);
