import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ui/ui.dart';

import '../library_config.dart';
import 'lecture_library_route.dart';
import 'tab_routes.dart';

part 'library_tab.g.dart';

/// A top-level tab of the lecture library: the shell's own, or an app's
/// (`LibraryConfig.tabs`).
final class LibraryTab {
  const LibraryTab({
    required this.name,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
    this.key,
  });

  /// What is saved when the listener makes it the start screen
  /// (`AppSettings.startDestination`): unique, and never renamed.
  final String name;

  /// Its label, in the interface's language.
  final String Function(AppLocalizations words) label;
  final IconData icon;
  final IconData selectedIcon;

  /// The tab's first page, with its other pages under it. Its path is
  /// absolute.
  final GoRoute route;
  final Key? key;

  String get location => route.path;

  NavTab navTab(AppLocalizations words) => NavTab(
    icon: icon,
    selectedIcon: selectedIcon,
    label: label(words),
    destinationKey: key,
  );
}

/// The shell's tabs, in order: the library, the app's own, then Progress
/// and Favorites. The one list the router's branches, the tab bar and the
/// start screen all follow.
@Riverpod(keepAlive: true)
List<LibraryTab> libraryTabs(Ref ref) => List.unmodifiable([
  LibraryTab(
    name: 'home',
    label: (w) => w.home,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    route: lectureLibraryRoute(),
    key: TestKeys.navHome,
  ),
  ...ref.read(libraryConfigProvider).tabs,
  LibraryTab(
    name: 'progress',
    label: (w) => w.progress,
    icon: Icons.trending_up_outlined,
    selectedIcon: Icons.trending_up,
    route: progressRoute(),
    key: TestKeys.navProgress,
  ),
  LibraryTab(
    name: 'favorites',
    label: (w) => w.favorites,
    icon: Icons.favorite_outline,
    selectedIcon: Icons.favorite,
    route: favoritesRoute(),
    key: TestKeys.navFavorites,
  ),
]);

extension StartTab on List<LibraryTab> {
  /// Where the tab saved as the start screen is; the library for a name no
  /// tab has.
  int startIndex(String saved) {
    final i = indexWhere((t) => t.name == saved);
    return i < 0 ? 0 : i;
  }
}
