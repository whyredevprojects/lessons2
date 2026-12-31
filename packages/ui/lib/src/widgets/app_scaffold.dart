import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

/// Visual configuration for a single top-level navigation tab. Production
/// callers materialise this from a domain enum (e.g. `LibraryTab` in
/// `app_shell`) so icons, labels, and test keys live in one place.
class NavTab {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final Key? destinationKey;

  const NavTab({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.destinationKey,
  });
}

const _previewTabs = <NavTab>[
  NavTab(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: 'Home',
    destinationKey: TestKeys.navHome,
  ),
  NavTab(
    icon: Icons.flag_outlined,
    selectedIcon: Icons.flag,
    label: 'Goals',
    destinationKey: TestKeys.navGoals,
  ),
  NavTab(
    icon: Icons.favorite_outline,
    selectedIcon: Icons.favorite,
    label: 'Favorites',
    destinationKey: TestKeys.navFavorites,
  ),
];

class AppScaffold extends StatelessWidget {
  final Widget body;
  final List<NavigationCrumb> breadcrumbs;
  final List<NavTab> tabs;
  final int currentNavIndex;
  final ValueChanged<int> onNavIndexChanged;
  final void Function(int index)? onNavLongPress;
  final void Function(int index)? onBreadcrumbTapped;
  final Widget? bottomBar;
  final List<Widget>? appBarActions;

  /// Shows a back button in the app bar that calls this; null shows none.
  /// The app bar sits above the tabs' own navigators, so it cannot tell
  /// whether the current tab has a page to go back to: the caller passes
  /// this only while it does.
  final VoidCallback? onBack;

  /// The app's menu, a drawer; the app bar shows its button wherever it
  /// shows no back button. Null for an app without one.
  final Widget? menu;

  /// Shows the menu's button beside the back button too.
  final bool menuBesideBack;

  /// A count on the menu's button, of something in it that is going on; none
  /// at 0.
  final int menuBadge;

  /// App bar title (hidden on compact screens while breadcrumbs show).
  final String title;

  const AppScaffold({
    super.key,
    required this.body,
    this.breadcrumbs = const [],
    this.tabs = _previewTabs,
    required this.currentNavIndex,
    required this.onNavIndexChanged,
    this.onNavLongPress,
    this.onBreadcrumbTapped,
    this.bottomBar,
    this.appBarActions,
    this.onBack,
    this.menu,
    this.menuBesideBack = false,
    this.menuBadge = 0,
    this.title = 'Lectures',
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = screenSizeOf(context);
    final isCompact = screenSize == ScreenSize.compact;

    final leading = [
      if (onBack != null)
        BackButton(key: TestKeys.appBarBack, onPressed: onBack),
      if (menu != null && (onBack == null || menuBesideBack))
        _MenuButton(key: TestKeys.menuButton, badge: menuBadge),
    ];
    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leadingWidth: leading.length > 1
          ? 2 * kMinInteractiveDimension + 8
          : null,
      leading: switch (leading) {
        [] => null,
        [final only] => only,
        _ => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: leading,
        ),
      },
      title: (isCompact && breadcrumbs.isNotEmpty) ? null : Text(title),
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
        drawer: menu,
        // Not beside Back, whose edge swipe (iOS) it would take.
        drawerEnableOpenDragGesture: onBack == null,
        body: contentColumn,
        bottomNavigationBar: NavigationBar(
          selectedIndex: currentNavIndex,
          onDestinationSelected: onNavIndexChanged,
          destinations: [
            for (var i = 0; i < tabs.length; i++)
              GestureDetector(
                onLongPress: () => onNavLongPress?.call(i),
                child: NavigationDestination(
                  key: tabs[i].destinationKey,
                  icon: Icon(tabs[i].icon),
                  selectedIcon: Icon(tabs[i].selectedIcon),
                  label: tabs[i].label,
                ),
              ),
          ],
        ),
      );
    }

    // Medium / Expanded — NavigationRail beside content. With no bottom
    // NavigationBar to clear the system bars, the body's bottom (and, in
    // landscape, the far side) is ours to keep clear; the app bar has the top.
    return Scaffold(
      appBar: appBar,
      drawer: menu,
      drawerEnableOpenDragGesture: onBack == null,
      body: SafeArea(
        top: false,
        child: Row(
          children: [
            NavigationRail(
              extended: screenSize == ScreenSize.expanded,
              minExtendedWidth: 180,
              selectedIndex: currentNavIndex,
              onDestinationSelected: onNavIndexChanged,
              destinations: [
                for (var i = 0; i < tabs.length; i++)
                  NavigationRailDestination(
                    icon: GestureDetector(
                      key: tabs[i].destinationKey,
                      onLongPress: () => onNavLongPress?.call(i),
                      child: Icon(tabs[i].icon),
                    ),
                    selectedIcon: GestureDetector(
                      onLongPress: () => onNavLongPress?.call(i),
                      child: Icon(tabs[i].selectedIcon),
                    ),
                    label: Text(tabs[i].label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: contentColumn),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({super.key, required this.badge});

  final int badge;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
    icon: Badge.count(
      count: badge,
      isLabelVisible: badge > 0,
      child: const DrawerButtonIcon(),
    ),
    onPressed: () => Scaffold.of(context).openDrawer(),
  );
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

@Preview(name: 'AppScaffold - goals tab')
Widget previewAppScaffoldGoals() => AppScaffold(
  body: const Center(child: Text('Goals content')),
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
