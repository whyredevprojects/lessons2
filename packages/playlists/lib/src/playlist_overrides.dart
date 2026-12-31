import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'make_playlist.dart';
import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_store.dart';
import 'your_playlists.dart';

export 'playlist_routes.dart' show playlistPages;

/// What an app with playlists puts in its `ProviderScope`, beside
/// [playlistPages] in its search's tab and `BackToPlaylistBar` under its mini
/// player.
List<Override> playlistOverrides({
  required PlaylistStore store,
  required PlaylistSource Function(Ref ref) source,
}) => [
  playlistStoreProvider.overrideWithValue(store),
  playlistSourceProvider.overrideWith(source),
  searchOffersProvider.overrideWithValue(
    SearchOffers(
      onQuestion: MakePlaylist.new,
      onEmpty: (search) => YourPlaylists(onTopic: search),
    ),
  ),
];
