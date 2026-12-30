import 'package:app_shell/lecture_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'book_route.dart';

/// The text shell's tabs, in order: the text, the lecture library
/// ("Classes"), the app's own (`LibraryConfig.tabs`), then Favorites. The one
/// list the router's branches, the tab bar and the start screen all follow.
///
/// A saved start screen no tab has the name of opens the first, the text;
/// so does `home`, which is both the lecture shell's default and the value of
/// everyone who never chose, so it can't mean "the catalog" here.
final textTabsProvider = Provider<List<LibraryTab>>(
  (ref) => List.unmodifiable([
    LibraryTab(
      name: 'text',
      label: (w) => w.text,
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      route: bookRoute(),
    ),
    LibraryTab(
      name: 'classes',
      label: (w) => w.classes,
      icon: Icons.headphones_outlined,
      selectedIcon: Icons.headphones,
      route: lectureLibraryRoute(pages: ref.read(libraryConfigProvider).pages),
      key: TestKeys.navHome,
    ),
    ...ref.read(libraryConfigProvider).tabs,
    LibraryTab(
      name: 'favorites',
      label: (w) => w.favorites,
      icon: Icons.favorite_outline,
      selectedIcon: Icons.favorite,
      route: favoritesRoute(),
      key: TestKeys.navFavorites,
    ),
  ]),
);

/// Where the lecture library is among [textTabsProvider]'s.
const classesTabIndex = 1;
