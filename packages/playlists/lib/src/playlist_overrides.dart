import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'my_playlists.dart';
import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_store.dart';
import 'search_offer.dart';

/// What an app with playlists puts in its `ProviderScope`, beside
/// `playlistsTab`, an `AddToPlaylistAction` and, under its mini player, a
/// `BackToPlaylistBar` in its `LibraryConfig`. [classesUnder] answers for a
/// page of its library.
List<Override> playlistOverrides({
  required PlaylistStore store,
  required PlaylistSource Function(Ref ref) source,
  required PlaylistClassesUnder Function(Ref ref) classesUnder,
}) => [
  playlistStoreProvider.overrideWithValue(store),
  playlistSourceProvider.overrideWith(source),
  playlistClassesUnderProvider.overrideWith(classesUnder),
  searchOffersProvider.overrideWithValue(
    const SearchOffers(onQuestion: SearchToPlaylist.new),
  ),
];
