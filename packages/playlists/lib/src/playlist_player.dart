import 'dart:async';
import 'dart:math';

import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'my_playlist.dart';
import 'my_playlists.dart';
import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';

/// A playlist as the player has it: without the parts it can't play.
class PlaylistParts extends ClassParts {
  PlaylistParts._(this.topic, this.playlist, this.places, {super.after})
    : super(
        id: 'playlist:${playlist.id}',
        title: topic.topic,
        location: playlistLocation(topic.id, playlist.id),
        parts: [
          for (final i in places)
            ClassPart(
              lecture: playlist.parts[i].lecture!,
              start: playlist.parts[i].start,
              end: playlist.parts[i].end,
              title: playlist.parts[i].title,
            ),
        ],
      );

  final PlaylistTopic topic;
  final Playlist playlist;

  /// The place in [playlist] of each of [parts].
  final List<int> places;
}

/// One of the listener's own, without what isn't in the app.
class MyParts extends ClassParts {
  MyParts._(this.playlistId, {required super.title, required this.items})
    : super(
        id: 'mine:$playlistId',
        location: myPlaylistLocation(playlistId),
        parts: [
          for (final (item, lecture) in items)
            if (item.start case final start?)
              ClassPart(
                lecture: lecture,
                start: start,
                end: item.end,
                title: item.title ?? lecture.title,
              )
            else
              ClassPart.whole(lecture),
        ],
      );

  final String playlistId;

  /// What each of [parts] is in the playlist.
  final List<(MyItem, Lecture)> items;
}

/// The playlist the listener left to go on in a class of it.
typedef WaitingPlaylist = ({ClassParts list, int index});

/// Plays playlists, and marks what was heard of them. State: the one that
/// waits while its class goes on.
class PlaylistPlayer extends Notifier<WaitingPlaylist?> {
  ProviderSubscription<PlaybackState>? _following;

  @override
  WaitingPlaylist? build() {
    ref.onDispose(() => _following?.close());
    return null;
  }

  /// From the part at [from] in [playlist], or the next that can be played.
  Future<void> play(PlaylistTopic topic, Playlist playlist, {int from = 0}) {
    final list = _parts(topic, playlist);
    final index = max(0, list.places.indexWhere((i) => i >= from));
    return _play(list, index);
  }

  /// One of the listener's own, from its item at [from], or the next that can
  /// be played. False when none can.
  Future<bool> playMine(MyPlaylist playlist, {int from = 0}) async {
    final content = ref.read(contentDataSourceProvider);
    final lectures = await Future.wait([
      for (final i in playlist.items)
        content
            .getLecture(i.classId)
            .then<Lecture?>((l) => l, onError: (_) => null),
    ]);
    final items = <(MyItem, Lecture)>[];
    var index = 0;
    for (final (i, lecture) in lectures.indexed) {
      if (lecture?.playableMedia == null) continue;
      if (i < from) index++;
      items.add((playlist.items[i], lecture!));
    }
    if (items.isEmpty) return false;
    await _play(
      MyParts._(playlist.id, title: playlist.name, items: items),
      min(index, items.length - 1),
    );
    return true;
  }

  /// Back to the one that waits, at the part after the one that was left.
  Future<void> goBack() async {
    if (state case (:final list, :final index)) {
      await _play(list, min(index + 1, list.parts.length - 1));
    }
  }

  Future<void> _play(ClassParts list, int index) {
    // Of the container, and never paused: it plays on while no page that
    // shows it is on screen.
    _following ??= ref.container.listen(playbackProvider, _follow);
    return ref.read(playbackProvider.notifier).playParts(list, from: index);
  }

  PlaylistParts _parts(PlaylistTopic topic, Playlist playlist) =>
      PlaylistParts._(topic, playlist, [
        for (final (i, p) in playlist.parts.indexed)
          if (p.playable) i,
      ], after: () => _after(topic, playlist));

  /// The next on the topic: one the listener has, or one that costs nothing
  /// because its parts were found already.
  Future<ClassParts?> _after(PlaylistTopic topic, Playlist playlist) async {
    PlaylistTopic? now() => ref
        .read(playlistsProvider)
        .value
        ?.where((t) => t.id == topic.id)
        .firstOrNull;
    var t = now();
    if (t == null) return null;
    Playlist? next(PlaylistTopic t) =>
        t.playlists.where((p) => p.number > playlist.number).lastOrNull;
    var found = next(t);
    if (found == null && (t.more ?? 0) > 0) {
      final made = await ref
          .read(playlistsProvider.notifier)
          .make(t.topic, t.languages);
      if (made.made == null) return null;
      t = made.topic ?? t;
      found = next(t);
    }
    return found == null ? null : _parts(t, found);
  }

  PlayingPart? _part;
  Duration _last = Duration.zero;
  Duration _heard = Duration.zero;

  /// Of a part, for it to count as heard.
  static const _enough = 0.6;

  void _follow(PlaybackState? before, PlaybackState now) {
    final marks = ref.read(playlistMarksProvider.notifier);
    if (now.part case PlayingPart(list: final PlaylistParts list) && final p) {
      if (p != _part) {
        _part = p;
        _heard = Duration.zero;
        _last = now.position;
        if (state != null) state = null;
        marks.reach(list.playlist.id, list.places[p.index]);
        return;
      }
      // Small steps forward while it plays; not what was skipped.
      final step = now.position - _last;
      _last = now.position;
      if (!now.isPlaying) return;
      if (step > Duration.zero &&
          step <= const Duration(seconds: 2) * max(1, now.speed)) {
        _heard += step;
      }
      if (_heard >= p.part.length * _enough) {
        marks.hear(list.playlist.parts[list.places[p.index]].key);
        if (p.isLast &&
            now.position >= p.part.end - const Duration(seconds: 3)) {
          marks.reach(list.playlist.id, list.playlist.parts.length);
        }
      }
      return;
    }
    if (now.part case PlayingPart(list: final MyParts list) && final p) {
      final mine = ref.read(myPlaylistsProvider.notifier);
      if (p != _part) {
        _part = p;
        if (state != null) state = null;
        mine.reach(list.playlistId, list.items[p.index].$1.key);
      } else if (p.isLast && now.isPlaying) {
        final end = p.part.whole ? now.duration : p.part.end;
        // To the start again, once it was heard to its end.
        if (now.position >= end - const Duration(seconds: 3)) {
          mine.reach(list.playlistId, null);
        }
      }
      return;
    }
    final left = before?.part;
    _part = null;
    if (left case PlayingPart(:final list, :final index)
        when (list is PlaylistParts || list is MyParts) &&
            now.part == null &&
            now.currentLecture?.id == left.part.lecture.id) {
      state = (list: list, index: index);
    } else if (state case (:final list, :final index)
        when now.currentLecture?.id != list.parts[index].lecture.id) {
      state = null;
    }
  }
}

final playlistPlayerProvider =
    NotifierProvider<PlaylistPlayer, WaitingPlaylist?>(PlaylistPlayer.new);
