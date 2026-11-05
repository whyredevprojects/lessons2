import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'text_routes.dart';

/// The text shell's tabs, in order. [name] is what a long-press saves as the
/// start screen (app_core's `AppSettings.startDestination`).
enum TextTab {
  text('Text', Icons.menu_book_outlined, Icons.menu_book, TextRoutes.home),
  classes(
    'Classes',
    Icons.headphones_outlined,
    Icons.headphones,
    '/',
    TestKeys.navHome,
  ),
  favorites(
    'Favorites',
    Icons.favorite_outline,
    Icons.favorite,
    '/favorites',
    TestKeys.navFavorites,
  ),
  progress(
    'Progress',
    Icons.trending_up_outlined,
    Icons.trending_up,
    '/progress',
    TestKeys.navProgress,
  );

  const TextTab(
    this.label,
    this.icon,
    this.selectedIcon,
    this.route, [
    this.key,
  ]);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final Key? key;

  NavTab get navTab => NavTab(
    icon: icon,
    selectedIcon: selectedIcon,
    label: label,
    destinationKey: key,
  );

  /// The tab a saved start screen names. Unknown names open the text, and
  /// so does `home`: it is both the lecture shell's default and the value of
  /// everyone who never chose, so it can't mean "the catalog" here.
  static TextTab byName(String name) {
    for (final t in values) {
      if (t.name == name) return t;
    }
    return text;
  }
}
