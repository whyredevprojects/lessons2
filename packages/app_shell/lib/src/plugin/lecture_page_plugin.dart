import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show IconData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';

/// Something an app adds to a class's page: [tabs] beside its player (notes
/// on the class, say), [links] under it to a page of the app's own (the text
/// it learns), or both, with their own data source. Zero or more per
/// app (`LibraryConfig.lecturePagePlugins`), shown in the app's order; the
/// shell knows nothing of what any of them shows.
abstract class LecturePagePlugin {
  const LecturePagePlugin();

  /// The plugin's tabs for [LecturePageScope.lecture]; empty when it has
  /// nothing for that class, or not yet. Called as the page builds: watch
  /// the plugin's own providers with [ref], and the tabs appear once their
  /// data is there. Don't watch the player here (the page would rebuild on
  /// every tick); listen to [LecturePageScope.position] inside a tab.
  ///
  /// A tab's id is unique across the app's plugins.
  List<LectureTab> tabs(WidgetRef ref, LecturePageScope scope) => const [];

  /// Buttons under the player that open other pages; as [tabs], empty when
  /// there is nothing for that class, and never watching the player.
  List<LectureLink> links(WidgetRef ref, LecturePageScope scope) => const [];
}

/// A button on a class's page that opens [location] over it, so Back returns
/// to the class: a page of the library's tab, the app's own ones
/// (`LibraryConfig.routes`) included.
@immutable
final class LectureLink {
  const LectureLink({
    required this.label,
    required this.icon,
    required this.location,
    this.onOpen,
  });

  final String label;
  final IconData icon;
  final String location;

  /// Called as the button opens [location], to prepare what it shows.
  final VoidCallback? onOpen;
}

/// The open class page, for a plugin. All playing goes through it, so the
/// player keeps one owner.
final class LecturePageScope {
  const LecturePageScope({
    required this.lecture,
    required this.position,
    required this.playFrom,
  });

  /// The page's class.
  final Lecture lecture;

  /// Where the player is in this class, playing or paused; null while it is
  /// not the class loaded.
  final ValueListenable<Duration?> position;

  /// Plays the class from [at], loading it first when it is not the one
  /// loaded.
  final void Function(Duration at) playFrom;
}
