import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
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
    this.opensLibraryPages = false,
    this.onReselected,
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

  /// Whether the library's pages (a class, a series) open over this tab's own,
  /// by `push`, so that Back returns to it (a search's results, say). Links
  /// from any other tab jump to the library's.
  final bool opensLibraryPages;

  /// A tap on the tab while it is on screen, at its first page.
  final void Function(WidgetRef ref)? onReselected;

  String get location => route.path;

  NavTab navTab(AppLocalizations words) => NavTab(
    icon: icon,
    selectedIcon: selectedIcon,
    label: label(words),
    destinationKey: key,
  );
}

/// The shell's tabs, in order: the library, the app's own, then
/// Favorites (unless [LibraryConfig.slimNavigation] has it in the menu). The one list the router's branches, the tab bar and the
/// start screen all follow.
@Riverpod(keepAlive: true)
List<LibraryTab> libraryTabs(Ref ref) => List.unmodifiable([
  LibraryTab(
    name: 'home',
    label: (w) => w.home,
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    route: lectureLibraryRoute(
      pages: [
        if (ref.read(libraryConfigProvider).slimNavigation)
          favoritesRoute(inLibrary: true),
        ...ref.read(libraryConfigProvider).pages,
      ],
    ),
    key: TestKeys.navHome,
  ),
  ...ref.read(libraryConfigProvider).tabs,
  if (!ref.read(libraryConfigProvider).slimNavigation)
    LibraryTab(
      name: favoritesTabName,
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
