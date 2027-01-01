import 'dart:async';

import 'package:app_shell/app_shell.dart' show hiddenLanguagesProvider;
import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playlist.dart';
import 'playlist_store.dart';

final playlistStoreProvider = Provider<PlaylistStore>(
  (ref) => MemoryPlaylistStore(),
);

/// The account's topics, as the server has them.
class Playlists extends AsyncNotifier<List<PlaylistTopic>> {
  @override
  Future<List<PlaylistTopic>> build() async =>
      await ref.watch(playlistSourceProvider)?.all() ?? const [];

  PlaylistSource get _source => ref.read(playlistSourceProvider)!;
  List<PlaylistTopic> get _now => state.value ?? const [];

  /// As [PlaylistSource.make]; what was made is then in the list.
  Future<({int? made, PlaylistTopic? topic})> make(
    String topic,
    List<String> languages,
  ) async {
    final source = _source;
    final result = await source.make(
      topic,
      languages,
      heard: ref.read(playlistMarksProvider).heard,
    );
    // Another account's by now, or nobody's.
    if (!ref.mounted || ref.read(playlistSourceProvider) != source) {
      return result;
    }
    if (result.topic case final t?) {
      state = AsyncData([
        t,
        for (final old in _now)
          if (old.id != t.id) old,
      ]);
    }
    return result;
  }

  Future<bool> delete({int? id, int? topic}) async {
    if (!await _source.delete(id: id, topic: topic)) return false;
    if (!ref.mounted) return true;
    state = AsyncData([
      for (final t in _now)
        if (t.id != topic)
          if (t.playlists.where((p) => p.id != id).toList() case final left
              when left.isNotEmpty)
            t.with_(left),
    ]);
    return true;
  }

  void linked(int id, Uri? link) => state = AsyncData([
    for (final t in _now)
      t.with_([for (final p in t.playlists) p.id == id ? p.linked(link) : p]),
  ]);
}

final playlistsProvider = AsyncNotifierProvider<Playlists, List<PlaylistTopic>>(
  Playlists.new,
);

/// The topic that [text] names, when the listener has playlists on it.
PlaylistTopic? topicNamed(List<PlaylistTopic>? topics, String text) =>
    topics?.where((t) => SavedAnswer.same(t.topic, text)).firstOrNull;

/// What was heard, and up to where, on this device.
typedef PlaylistMarks = ({Set<String> heard, Map<int, int> places});

class PlaylistMarksNotifier extends Notifier<PlaylistMarks> {
  /// The server takes no more.
  static const _most = 2000;

  PlaylistStore get _store => ref.read(playlistStoreProvider);

  @override
  PlaylistMarks build() {
    final store = ref.watch(playlistStoreProvider);
    return (heard: store.heard.toSet(), places: store.places);
  }

  void hear(String key) {
    if (state.heard.contains(key)) return;
    final heard = [...state.heard, key];
    if (heard.length > _most) heard.removeRange(0, heard.length - _most);
    state = (heard: heard.toSet(), places: state.places);
    unawaited(_store.saveHeard(heard));
  }

  void reach(int playlist, int part) {
    if (state.places[playlist] == part) return;
    final places = {...state.places, playlist: part};
    state = (heard: state.heard, places: places);
    unawaited(_store.savePlaces(places));
  }
}

final playlistMarksProvider =
    NotifierProvider<PlaylistMarksNotifier, PlaylistMarks>(
      PlaylistMarksNotifier.new,
    );

extension MarksOf on PlaylistMarks {
  /// Heard to its end, or every part of it by itself.
  bool heardAll(Playlist p) =>
      places[p.id] == p.parts.length ||
      p.parts.every((x) => heard.contains(x.key));

  /// The part to go on with; 0 for the start.
  int placeIn(Playlist p) => switch (places[p.id]) {
    final at? when at < p.parts.length => at,
    _ => 0,
  };
}

/// The languages the next new playlist is in: the last chosen, else those the
/// listener has classes shown in.
class PlaylistLanguages extends Notifier<List<String>> {
  @override
  List<String> build() {
    final all = ref.watch(playlistSourceProvider)?.languages ?? const [];
    List<String> among(bool Function(String) keep) => [
      for (final l in all)
        if (keep(l)) l,
    ];
    final chosen = ref.watch(playlistStoreProvider).languages;
    final had = among((l) => chosen?.contains(l) ?? false);
    if (had.isNotEmpty) return had;
    final hidden = ref.watch(hiddenLanguagesProvider);
    final shown = among((l) => !hidden.contains(l));
    return shown.isEmpty ? all : shown;
  }

  void choose(List<String> codes) {
    if (codes.isEmpty) return;
    state = codes;
    unawaited(ref.read(playlistStoreProvider).saveLanguages(codes));
  }
}

final playlistLanguagesProvider =
    NotifierProvider<PlaylistLanguages, List<String>>(PlaylistLanguages.new);
