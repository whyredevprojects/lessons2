import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'text_routes.dart';

/// The text shell's tabs, in order. [name] is what a long-press saves as the
/// start screen (app_core's `AppSettings.startDestination`).
enum TextTab {
  text(_text, Icons.menu_book_outlined, Icons.menu_book, TextRoutes.home),
  classes(
    _classes,
    Icons.headphones_outlined,
    Icons.headphones,
    '/',
    TestKeys.navHome,
  ),
  favorites(
    _favorites,
    Icons.favorite_outline,
    Icons.favorite,
    '/favorites',
    TestKeys.navFavorites,
  ),
  progress(
    _progress,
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

  /// Its label, in the interface's language.
  final String Function(AppLocalizations words) label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final Key? key;

  NavTab navTab(AppLocalizations words) => NavTab(
    icon: icon,
    selectedIcon: selectedIcon,
    label: label(words),
    destinationKey: key,
  );

  static String _text(AppLocalizations w) => w.text;
  static String _classes(AppLocalizations w) => w.classes;
  static String _favorites(AppLocalizations w) => w.favorites;
  static String _progress(AppLocalizations w) => w.progress;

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
