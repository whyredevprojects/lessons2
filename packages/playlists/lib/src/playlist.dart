import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A part of a class, as a playlist has it.
final class PlaylistPart {
  const PlaylistPart({
    required this.classId,
    required this.entry,
    required this.start,
    required this.end,
    required this.title,
    required this.language,
    this.lecture,
  });

  final String classId;

  /// Its place among the notes on the class, which with [classId] is what the
  /// server knows it by.
  final int entry;
  final Duration start;
  final Duration end;
  final String title;
  final String language;

  /// Null when the app doesn't have the class: one newer than its catalog.
  final Lecture? lecture;

  String get key => '$classId:$entry';
  Duration get length => end - start;
  bool get playable => lecture?.playableMedia != null;
}

final class Playlist {
  const Playlist({
    required this.id,
    required this.number,
    required this.at,
    required this.languages,
    required this.parts,
    this.link,
  });

  final int id;

  /// The first on its topic is 1.
  final int number;
  final DateTime at;
  final List<String> languages;
  final List<PlaylistPart> parts;

  /// Of its public page; null while it is the listener's alone.
  final Uri? link;

  int get seconds => parts.fold(0, (sum, p) => sum + p.length.inSeconds);

  Playlist linked(Uri? link) => Playlist(
    id: id,
    number: number,
    at: at,
    languages: languages,
    parts: parts,
    link: link,
  );
}

/// What the listener named, with what they were given on it.
final class PlaylistTopic {
  const PlaylistTopic({
    required this.id,
    required this.topic,
    required this.languages,
    required this.playlists,
    this.more,
  });

  final int id;
  final String topic;
  final List<String> languages;

  /// The last made first; never empty.
  final List<Playlist> playlists;

  /// How many more there are in what was found; null when it isn't known.
  final int? more;

  PlaylistTopic with_(List<Playlist> playlists) => PlaylistTopic(
    id: id,
    topic: topic,
    languages: languages,
    playlists: playlists,
    more: more,
  );
}

/// Why there is no playlist.
enum PlaylistRefusal {
  /// The money of everyone together, for the month or the day.
  month,
  day,

  /// This listener's new topics.
  userMonth,
  userDay,
  signIn,
  short,

  /// Not a topic to make one on.
  topic,

  /// The listener may be in danger, and is told where to turn.
  help,
  failed;

  /// What the server calls it.
  static PlaylistRefusal of(Object? error) => switch (error) {
    'month' => month,
    'day' => day,
    'user_month' => userMonth,
    'user_day' => userDay,
    'signin' => signIn,
    'short' => short,
    'topic' => topic,
    'help' => help,
    _ => failed,
  };

  /// When it can be again; null when waiting is not what it takes. The server
  /// counts its days in UTC.
  DateTime? back(DateTime now) {
    final utc = now.toUtc();
    return switch (this) {
      day || userDay => DateTime.utc(utc.year, utc.month, utc.day + 1),
      month || userMonth => DateTime.utc(utc.year, utc.month + 1),
      _ => null,
    };
  }

  bool get isTheirs => this == userDay || this == userMonth;
}

class PlaylistRefused implements Exception {
  const PlaylistRefused(this.why);

  final PlaylistRefusal why;

  @override
  String toString() => 'PlaylistRefused(${why.name})';
}

/// Where the playlists come from: the app's server, with the listener's
/// account.
abstract interface class PlaylistSource {
  bool get signedIn;

  /// The languages there can be parts in, by code.
  List<String> get languages;

  /// Those of the account, the topic of the last made first. Throws when they
  /// can't be had.
  Future<List<PlaylistTopic>> all();

  /// A playlist on [topic], another one when there is one, without the parts
  /// in [heard]. [made] is null when nothing (more) was found; [topic] is then
  /// null too, unless there were some before. Throws [PlaylistRefused].
  Future<({int? made, PlaylistTopic? topic})> make(
    String topic,
    List<String> languages, {
    Iterable<String> heard,
  });

  /// Deletes one, or everything on a topic. False when that is not certain.
  Future<bool> delete({int? id, int? topic});

  /// Makes one public: a page on the site. Null when that failed.
  Future<Uri?> share(int id);

  /// Takes it down. False when that is not certain.
  Future<bool> unshare(int id);

  /// Something is wrong with it. False when that didn't get there.
  Future<bool> report(int id);

  /// The page of a class on the site, from [at].
  Uri classPage(String classId, Duration at);

  /// Opens the app's sign-in, and comes back.
  void signIn(BuildContext context);
}

/// The app's own; null for an app without playlists.
final playlistSourceProvider = Provider<PlaylistSource?>((ref) => null);
