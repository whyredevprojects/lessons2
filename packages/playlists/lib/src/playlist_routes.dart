import 'package:go_router/go_router.dart';

import 'playlist_page.dart';
import 'your_playlists.dart';

/// Under the search's tab (`classSearchTab(pages: …)`).
const playlistsLocation = '/search/playlists';

String playlistLocation(int topicId, [int? playlistId]) =>
    '$playlistsLocation/$topicId${playlistId == null ? '' : '?p=$playlistId'}';

List<GoRoute> playlistPages() => [
  GoRoute(
    path: 'playlists',
    builder: (context, state) => const PlaylistsPage(),
    routes: [
      GoRoute(
        path: ':topic',
        builder: (context, state) => PlaylistPage(
          topicId: int.tryParse(state.pathParameters['topic']!) ?? 0,
          playlistId: int.tryParse(state.uri.queryParameters['p'] ?? ''),
        ),
      ),
    ],
  ),
];
