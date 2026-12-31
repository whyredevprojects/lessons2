import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';

/// The public addresses of an app's classes: what "Share" gives out, and what
/// a tapped link opens here. They are the website's own, so a link works for
/// whoever doesn't have the app, and as long as the site does.
abstract class ClassLinks {
  const ClassLinks();

  /// The page of the class [lectureId], in the language of [words] where the
  /// site has one for each. Of a class the app doesn't know too.
  Uri of(String lectureId, AppLocalizations words);

  /// Said under the title when a class is shared, beside its own subtitle:
  /// whose classes these are, where the subtitle doesn't say.
  String? credit(AppLocalizations words) => null;

  /// What [link] is of here; null when it is no class's page.
  LinkedClass? read(Uri link);
}

/// What a link to a class opens: the class, or the series of its parts.
@immutable
final class LinkedClass {
  const LinkedClass(this.target, {this.at});

  final UserTarget target;

  /// The time in the class that the link is to; null for its beginning.
  final Duration? at;

  @override
  bool operator ==(Object other) =>
      other is LinkedClass && other.target == target && other.at == at;

  @override
  int get hashCode => Object.hash(target, at);

  @override
  String toString() => 'LinkedClass($target, at: $at)';
}
