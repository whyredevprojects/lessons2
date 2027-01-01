import 'dart:async';

import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'my_playlist.dart';
import 'playlist_providers.dart';

/// The classes on a page of the library and under it, in order.
typedef PlaylistClassesUnder =
    Future<List<({String id, int seconds})>> Function(UserTarget page);

/// The app's own.
final playlistClassesUnderProvider = Provider<PlaylistClassesUnder>(
  (ref) =>
      (_) async => const [],
);

/// The listener's own playlists, on this device; the last changed first.
class MyPlaylists extends Notifier<List<MyPlaylist>> {
  @override
  List<MyPlaylist> build() => _sorted([
    for (final text in ref.watch(playlistStoreProvider).mine)
      ?MyPlaylist.decode(text),
  ]);

  static List<MyPlaylist> _sorted(List<MyPlaylist> all) =>
      all..sort((a, b) => b.changedAt.compareTo(a.changedAt));

  MyPlaylist? withId(String id) => state.where((p) => p.id == id).firstOrNull;

  MyPlaylist create(String name, {List<MyItem> items = const [], int? from}) {
    final now = DateTime.now();
    final made = MyPlaylist(
      id: now.microsecondsSinceEpoch.toRadixString(36),
      name: name,
      items: _once(items),
      changedAt: now,
      from: from,
    );
    _put(made);
    return made;
  }

  /// Adds what isn't in it yet, and says how many that were.
  int add(String id, List<MyItem> items) {
    final list = withId(id);
    if (list == null) return 0;
    final all = _once([...list.items, ...items]);
    final added = all.length - list.items.length;
    if (added > 0) change(id, items: all);
    return added;
  }

  void change(String id, {String? name, List<MyItem>? items}) {
    if (withId(id) case final list?) {
      _put(list.copyWith(name: name, items: items, changedAt: DateTime.now()));
    }
  }

  /// The listener is at the item with this key; null at the end of it all.
  void reach(String id, String? key) {
    final list = withId(id);
    if (list != null && list.at != key) _put(list.reached(key));
  }

  void delete(String id) {
    state = [
      for (final p in state)
        if (p.id != id) p,
    ];
    unawaited(ref.read(playlistStoreProvider).deleteMine(id));
  }

  void _put(MyPlaylist list) {
    state = _sorted([
      for (final p in state)
        if (p.id != list.id) p,
      list,
    ]);
    unawaited(ref.read(playlistStoreProvider).saveMine(list.id, list.encode()));
  }

  static List<MyItem> _once(List<MyItem> items) {
    final keys = <String>{};
    return [
      for (final i in items)
        if (keys.add(i.key)) i,
    ];
  }
}

final myPlaylistsProvider = NotifierProvider<MyPlaylists, List<MyPlaylist>>(
  MyPlaylists.new,
);
