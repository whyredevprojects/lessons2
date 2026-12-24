import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'plugin/lecture_page_plugin.dart';

part 'library_config.g.dart';

/// What an app sets about the lecture library, beside its data: its name
/// and the optional parts it turns on. The defaults add nothing.
final class LibraryConfig {
  const LibraryConfig({
    this.title = 'Lectures',
    this.showMenu = false,
    this.homeHeader,
    this.onAbout,
    this.lecturePagePlugins = const [],
    this.underMiniPlayer,
    this.routes = const [],
  });

  /// The app bar's title.
  final String title;

  /// Whether the app bar has a menu: the catalog's areas, Downloads,
  /// Settings and (with [onAbout]) About. For an app whose catalog has
  /// areas, or that offers something only Settings changes.
  final bool showMenu;

  /// Shown at the top of the home page, and above the first-launch choice
  /// of an area.
  final WidgetBuilder? homeHeader;

  /// Opens the app's About, from the menu.
  final void Function(BuildContext context)? onAbout;

  /// What the app adds to a class's page, in order.
  final List<LecturePagePlugin> lecturePagePlugins;

  /// Attached under the mini player and shown with it, on every page (an
  /// offer about the class playing, say); empty when it has nothing to show.
  final WidgetBuilder? underMiniPlayer;

  /// Pages of the app's own in the library's tab, beside the library's under
  /// `/` (so their paths are relative), for a [LectureLink] to open. Read
  /// once, when the router is made.
  final List<RouteBase> routes;
}

/// The app's [LibraryConfig]; an app overrides it with its own.
@Riverpod(keepAlive: true)
LibraryConfig libraryConfig(Ref ref) => const LibraryConfig();
