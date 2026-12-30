import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'class_languages.dart';
import 'items_action.dart';
import 'plugin/lecture_page_plugin.dart';
import 'router/library_tab.dart';

part 'library_config.g.dart';

/// What an app sets about the lecture library, beside its data: its name
/// and the optional parts it turns on. The defaults add nothing.
final class LibraryConfig {
  const LibraryConfig({
    this.title = 'Lectures',
    this.classLanguages,
    this.homeHeader,
    this.onAbout,
    this.lecturePagePlugins = const [],
    this.underMiniPlayer,
    this.appBarActions = const [],
    this.itemsActions = const [],
    this.tabs = const [],
    this.pages = const [],
  });

  /// The app bar's title.
  final String title;

  /// The languages the listener can choose classes in; null for an app whose
  /// classes are all in one. [LanguageFilterButton] goes in [appBarActions].
  final ClassLanguages? classLanguages;

  /// Shown at the top of the home page.
  final WidgetBuilder? homeHeader;

  /// Opens the app's About, from the menu.
  final void Function(BuildContext context)? onAbout;

  /// What the app adds to a class's page, in order.
  final List<LecturePagePlugin> lecturePagePlugins;

  /// Attached under the mini player and shown with it, on every page (an
  /// offer about the class playing, say); empty when it has nothing to show.
  final WidgetBuilder? underMiniPlayer;

  /// Buttons in the app bar on every page, before the shell's own (a filter
  /// of the whole catalog, say).
  final List<Widget> appBarActions;

  /// What can be done with a page's classes, one class, or several items
  /// picked from a list (setting them as a goal, say).
  final List<ItemsAction> itemsActions;

  /// Tabs of the app's own, after the library's (the text its classes learn,
  /// say). A [LectureLink] can open their pages. Read once, when the router
  /// is made.
  final List<LibraryTab> tabs;

  /// Pages of the app's own in the library's tab (a search, say), with paths
  /// under its root. Open them with `openInLibrary`. Read once, as [tabs] is.
  final List<GoRoute> pages;
}

/// The app's [LibraryConfig]; an app overrides it with its own.
@Riverpod(keepAlive: true)
LibraryConfig libraryConfig(Ref ref) => const LibraryConfig();
