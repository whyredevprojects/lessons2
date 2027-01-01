import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:playlists/playlists.dart' show PlaylistRefused;

/// What the listener knows already, as the server numbers it.
enum GoalLevel {
  beginning(1),
  some(2),
  depth(3);

  const GoalLevel(this.code);

  final int code;
}

/// What is asked for.
typedef GoalWish = ({String topic, GoalLevel level, List<String> languages});

/// A class that was chosen, whole.
final class ChosenClass {
  const ChosenClass({required this.lectures, required this.line, this.name});

  /// All of its recordings, in order.
  final List<Lecture> lectures;

  /// The chapter or maamar that several recordings teach.
  final String? name;

  /// What it is about, in a sentence that AI wrote.
  final String line;

  String get title => name ?? lectures.first.title;
  int get seconds => lectures.fold(0, (n, l) => n + l.durationSeconds.round());
}

final class ChosenGoal {
  const ChosenGoal({
    required this.wish,
    required this.classes,
    required this.othersNear,
    this.key,
  });

  /// As it was asked, its topic as the server takes it ("this week's parsha"
  /// by its name).
  final GoalWish wish;

  /// In the order to learn them.
  final List<ChosenClass> classes;

  /// Whether there are classes near the topic at another level.
  final bool othersNear;

  /// What to report it by.
  final String? key;
}

/// Who chooses the classes: the app's server, for the listener's account.
abstract interface class GoalChooser {
  bool get signedIn;

  /// The codes of the languages there are notes in.
  List<String> get languages;

  /// Leaves out classes that were all [done]. Throws a [PlaylistRefused].
  Future<ChosenGoal> choose(GoalWish wish, {Iterable<String> done = const []});

  Future<bool> report(ChosenGoal goal);
  void signIn(BuildContext context);
}
