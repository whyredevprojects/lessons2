import 'package:app_shell/lecture_library.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import 'make_playlist.dart';
import 'my_playlist_page.dart';
import 'playlist_page.dart';
import 'playlists_page.dart';

const playlistsLocation = '/playlists';

/// Where AI is asked for one.
const makePlaylistLocation = '$playlistsLocation/new';

/// Of a topic AI made playlists on.
String playlistLocation(int topicId, [int? playlistId]) =>
    '$playlistsLocation/topic/$topicId'
    '${playlistId == null ? '' : '?p=$playlistId'}';

/// Of one of the listener's own.
String myPlaylistLocation(String id) =>
    '$playlistsLocation/mine/${Uri.encodeComponent(id)}';

/// The Playlists tab, for `LibraryConfig.tabs`.
LibraryTab playlistsTab() => LibraryTab(
  // Saved on listeners' devices as their start screen: never renamed.
  name: 'playlists',
  label: (words) => words.playlistsTab,
  icon: Icons.queue_music,
  selectedIcon: Icons.queue_music,
  key: TestKeys.navPlaylists,
  opensLibraryPages: true,
  route: GoRoute(
    path: playlistsLocation,
    builder: (context, state) => const PlaylistsPage(),
    routes: [
      GoRoute(
        path: 'new',
        builder: (context, state) => const MakePlaylistPage(),
      ),
      GoRoute(
        path: 'topic/:topic',
        builder: (context, state) => PlaylistPage(
          topicId: int.tryParse(state.pathParameters['topic']!) ?? 0,
          playlistId: int.tryParse(state.uri.queryParameters['p'] ?? ''),
        ),
      ),
      GoRoute(
        path: 'mine/:id',
        builder: (context, state) =>
            MyPlaylistPage(state.pathParameters['id']!),
      ),
    ],
  ),
);
