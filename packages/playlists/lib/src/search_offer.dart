import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist.dart';
import 'playlist_maker.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';

/// "Turn this into a playlist", over what a search found: on its way to the
/// Playlists tab, where it is made and stays. Like "Answer with AI", it isn't
/// there where the server has none, and asks nothing without a tap.
class SearchToPlaylist extends ConsumerWidget {
  const SearchToPlaylist(this.topic, this.meant, {super.key});

  final String topic;

  /// What the server takes the topic to mean, where that depends on the day:
  /// "Parshas Shemos", under which it makes and keeps the playlist.
  final String? meant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = ref.watch(playlistSourceProvider);
    if (source == null) return const SizedBox.shrink();
    final topics = ref.watch(playlistsProvider).value;
    final had = [topic, ?meant].map((t) => topicNamed(topics, t)).nonNulls;
    if (had.isEmpty && ref.watch(answersNowProvider).value == null) {
      return const SizedBox.shrink();
    }
    final words = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card.filled(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: const Icon(Icons.queue_music),
          title: Text(
            had.isEmpty ? words.playlistFromSearch : words.playlistOpen,
          ),
          // Said before the tap that sends it, as the App Store asks.
          subtitle: had.isEmpty ? Text(words.playlistFromSearchHow) : null,
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            if (had.firstOrNull case final topic?) {
              return context.go(playlistLocation(topic.id));
            }
            final maker = ref.read(playlistMakerProvider.notifier);
            if (source.signedIn) {
              makePlaylist(context, ref, topic);
            } else {
              maker.draft(topic);
            }
            context.go(makePlaylistLocation);
          },
        ),
      ),
    );
  }
}
