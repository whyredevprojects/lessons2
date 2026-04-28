import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;

  /// When true (default), the last crumb is treated as the current page —
  /// rendered bold and non-tappable. Set to false on pages that do not append
  /// themselves to the breadcrumb list (e.g. [LecturePage], [SeriesPage]).
  final bool breadcrumbsIncludeCurrentPage;
  final int currentNavIndex;
  final ValueChanged<int> onNavIndexChanged;
  final void Function(int index)? onBreadcrumbTapped;
  final Widget? bottomBar;
  final List<Widget>? appBarActions;

  /// Content for the navigation drawer shown on compact screens.
  ///
  /// On compact layout this is wrapped in a [Drawer] and Flutter
  /// auto-inserts the hamburger icon. On medium/expanded it is ignored;
  /// use [appBarActions] for equivalent actions.
  final Widget? drawerContent;

  const AppScaffold({
    super.key,
    required this.body,
    this.breadcrumbs = const [],
    this.breadcrumbsIncludeCurrentPage = true,
    required this.currentNavIndex,
    required this.onNavIndexChanged,
    this.onBreadcrumbTapped,
    this.bottomBar,
    this.appBarActions,
    this.drawerContent,
  });

  static const _railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: Text('Home'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.favorite_outline),
      selectedIcon: Icon(Icons.favorite),
      label: Text('Favorites'),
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
                includeCurrentPage: breadcrumbsIncludeCurrentPage,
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
            includeCurrentPage: breadcrumbsIncludeCurrentPage,
            onTapped: onBreadcrumbTapped,
          ),
        Expanded(child: body),
        if (bottomBar != null) bottomBar!,
      ],
    );

    if (isCompact) {
      return Scaffold(
        appBar: appBar,
        drawer: drawerContent != null ? Drawer(child: drawerContent!) : null,
        body: contentColumn,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentNavIndex,
          onDestinationSelected: onNavIndexChanged,
          destinations: const [
            NavigationDestination(
              key: TestKeys.navHome,
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              key: TestKeys.navFavorites,
              icon: Icon(Icons.favorite_outline),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favorites',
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
            destinations: _railDestinations,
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
  final bool includeCurrentPage;
  final void Function(int index)? onTapped;

  const _BreadcrumbBar({
    required this.breadcrumbs,
    this.includeCurrentPage = true,
    this.onTapped,
  });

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
          final isCurrent =
              includeCurrentPage && index == breadcrumbs.length - 1;
          return GestureDetector(
            key: TestKeys.breadcrumbItem(index),
            onTap: isCurrent ? null : () => onTapped?.call(index),
            child: Center(
              child: Text(
                crumb.title,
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

@Preview(name: 'AppScaffold - favorites tab')
Widget previewAppScaffoldFavorites() => AppScaffold(
  body: const Center(child: Text('Favorites content')),
  currentNavIndex: 1,
  onNavIndexChanged: (_) {},
);

@Preview(name: 'AppScaffold - with breadcrumbs')
Widget previewAppScaffoldBreadcrumbs() => AppScaffold(
  body: const Center(child: Text('Lecture content')),
  currentNavIndex: 0,
  onNavIndexChanged: (_) {},
  breadcrumbs: const [
    NavigationCrumb(
      title: 'Torah Study',
      target: NavigationChild.subTag(
        NavigationTag(id: 'torah', title: 'Torah Study'),
      ),
    ),
    NavigationCrumb(
      title: 'Genesis',
      target: NavigationChild.subTag(
        NavigationTag(id: 'genesis', title: 'Genesis'),
      ),
    ),
  ],
);
