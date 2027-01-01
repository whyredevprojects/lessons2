import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'playlist.dart';

/// One thing in a listener's own playlist: a whole class, or the part of one
/// that came from a playlist that AI made.
@immutable
final class MyItem {
  const MyItem.whole(this.classId, {required this.seconds})
    : start = null,
      title = null,
      language = null;

  MyItem.part(PlaylistPart part)
    : classId = part.classId,
      seconds = part.length.inSeconds,
      start = part.start,
      title = part.title,
      language = part.language;

  const MyItem._(
    this.classId, {
    required this.seconds,
    this.start,
    this.title,
    this.language,
  });

  final String classId;

  /// How long it is.
  final int seconds;

  /// Where the part begins; null for the whole class.
  final Duration? start;

  /// The part's, as AI named it; a class has its own.
  final String? title;
  final String? language;

  bool get isPart => start != null;
  Duration get end => (start ?? Duration.zero) + Duration(seconds: seconds);

  /// Unique in a playlist.
  String get key => switch (start) {
    final start? => '$classId@${start.inSeconds}',
    null => classId,
  };

  Map<String, Object?> _toJson() => {
    'c': classId,
    'l': seconds,
    if (start case final start?) 's': start.inSeconds,
    't': ?title,
    'lang': ?language,
  };

  static MyItem _fromJson(Map<String, dynamic> json) => MyItem._(
    json['c'] as String,
    seconds: json['l'] as int,
    start: switch (json['s']) {
      final int s => Duration(seconds: s),
      _ => null,
    },
    title: json['t'] as String?,
    language: json['lang'] as String?,
  );
}

/// A playlist the listener puts together: it stays as they leave it.
@immutable
final class MyPlaylist {
  const MyPlaylist({
    required this.id,
    required this.name,
    required this.items,
    required this.changedAt,
    this.at,
    this.from,
  });

  final String id;
  final String name;
  final List<MyItem> items;
  final DateTime changedAt;

  /// The [MyItem.key] the listener is up to; null for the start.
  final String? at;

  /// The playlist AI made that it is a copy of ([Playlist.id]).
  final int? from;

  int get seconds => items.fold(0, (sum, i) => sum + i.seconds);

  /// The place of [at]; 0 when it is gone.
  int get place {
    final i = items.indexWhere((i) => i.key == at);
    return i < 0 ? 0 : i;
  }

  MyPlaylist copyWith({
    String? name,
    List<MyItem>? items,
    DateTime? changedAt,
  }) => MyPlaylist(
    id: id,
    name: name ?? this.name,
    items: items ?? this.items,
    changedAt: changedAt ?? this.changedAt,
    at: at,
    from: from,
  );

  MyPlaylist reached(String? at) => MyPlaylist(
    id: id,
    name: name,
    items: items,
    changedAt: changedAt,
    at: at,
    from: from,
  );

  String encode() => jsonEncode({
    'id': id,
    'name': name,
    'changed': changedAt.millisecondsSinceEpoch,
    'at': ?at,
    'from': ?from,
    'items': [for (final i in items) i._toJson()],
  });

  /// Null for what can't be read.
  static MyPlaylist? decode(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return MyPlaylist(
        id: json['id'] as String,
        name: json['name'] as String,
        changedAt: DateTime.fromMillisecondsSinceEpoch(json['changed'] as int),
        at: json['at'] as String?,
        from: json['from'] as int?,
        items: [
          for (final i in json['items'] as List)
            MyItem._fromJson(i as Map<String, dynamic>),
        ],
      );
    } on Object {
      return null;
    }
  }
}
