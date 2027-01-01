import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';

/// A part of a class to play: from [start] to [end] in it, or the [whole]
/// class.
@immutable
class ClassPart {
  const ClassPart({
    required this.lecture,
    required this.start,
    required this.end,
    required this.title,
  }) : whole = false;

  ClassPart.whole(this.lecture)
    : start = Duration.zero,
      end = Duration(seconds: lecture.durationSeconds.round()),
      title = lecture.title,
      whole = true;

  final Lecture lecture;
  final Duration start;

  /// Of a [whole] class the catalog's length, which the audio's may pass.
  final Duration end;

  /// Hearing it is hearing the class: its place is kept, and at its end it was
  /// heard.
  final bool whole;

  /// What this part is about; the class has a title of its own.
  final String title;

  Duration get length => end - start;

  bool contains(Duration position) =>
      whole || position >= start && position <= end;
}

/// Parts of classes that play one after another (a playlist, say).
@immutable
class ClassParts {
  const ClassParts({
    required this.id,
    required this.title,
    required this.parts,
    this.after,
    this.location,
  });

  /// What whoever made it knows it by.
  final String id;
  final String title;
  final List<ClassPart> parts;

  /// What plays after the last part, when autoplay is on; null for nothing.
  final Future<ClassParts?> Function()? after;

  /// The page they are on, which the shell knows how to open.
  final String? location;
}

/// The part that is loaded. [PlaybackState.position] is the place in the
/// whole class, as ever.
@immutable
class PlayingPart {
  const PlayingPart(this.list, this.index);

  final ClassParts list;
  final int index;

  ClassPart get part => list.parts[index];
  bool get isFirst => index == 0;
  bool get isLast => index == list.parts.length - 1;

  @override
  bool operator ==(Object other) =>
      other is PlayingPart &&
      identical(other.list, list) &&
      other.index == index;

  @override
  int get hashCode => Object.hash(identityHashCode(list), index);
}
