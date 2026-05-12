import 'package:flutter/material.dart';
import 'package:ui/ui.dart';

/// The top-level navigation tabs.
///
/// Single source of truth for tab presentation (icon, label, key) and routing
/// (index, route). `main_scaffold` materialises the AppScaffold tabs list
/// from `NavDestination.values`; the router uses `byName` to resolve the
/// persisted start-destination string back to a route.
enum NavDestination {
  home(
    0,
    '/',
    'Home',
    Icons.home_outlined,
    Icons.home,
    TestKeys.navHome,
  ),
  progress(
    1,
    '/progress',
    'Progress',
    Icons.trending_up_outlined,
    Icons.trending_up,
    TestKeys.navProgress,
  ),
  favorites(
    2,
    '/favorites',
    'Favorites',
    Icons.favorite_outline,
    Icons.favorite,
    TestKeys.navFavorites,
  );

  const NavDestination(
    this.navIndex,
    this.route,
    this.displayName,
    this.icon,
    this.selectedIcon,
    this.testKey,
  );

  final int navIndex;
  final String route;
  final String displayName;
  final IconData icon;
  final IconData selectedIcon;
  final Key testKey;

  static NavDestination? fromIndex(int index) {
    for (final d in values) {
      if (d.navIndex == index) return d;
    }
    return null;
  }

  /// Safe parse from the persisted [AppSettings.startDestination] string.
  /// Unknown values fall back to [NavDestination.home].
  static NavDestination byName(String name) {
    for (final d in values) {
      if (d.name == name) return d;
    }
    return home;
  }
}
