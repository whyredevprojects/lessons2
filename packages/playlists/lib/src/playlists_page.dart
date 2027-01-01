import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show ListRow, TestKeys;

import 'my_playlist.dart';
import 'my_playlists.dart';
import 'playlist.dart';
import 'playlist_maker.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// The Playlists tab: the two ways to make one, then the listener's own, and
/// those that AI made, by topic.
class PlaylistsPage extends ConsumerWidget {
  const PlaylistsPage({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final words = context.l10n;
    final name = await askPlaylistName(
      context,
      title: words.playlistNew,
      action: words.playlistCreate,
    );
    if (name == null || !context.mounted) return;
    final made = ref.read(myPlaylistsProvider.notifier).create(name);
    context.go(myPlaylistLocation(made.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final source = ref.watch(playlistSourceProvider);
    final mine = ref.watch(myPlaylistsProvider);
    final made = ref.watch(playlistsProvider);
    final topics = made.value ?? const <PlaylistTopic>[];
    final busy = ref.watch(playlistMakerProvider.select((m) => m.busy));
    final on = ref.watch(playlistMakerProvider.select((m) => m.topic));
    final failed = made.hasError && !made.hasValue;
    final how = mine.isEmpty && topics.isEmpty;
    return KeyedSubtree(
      key: TestKeys.page('playlists'),
      child: PlaylistsSurface(
        children: [
          if (source != null)
            _Start(
              icon: Icons.auto_awesome_outlined,
              title: words.playlistWithAi,
              how: !source.signedIn
                  ? words.playlistNeedsAccount
                  : how
                  ? words.playlistWithAiHow
                  : null,
              onTap: () => context.go(makePlaylistLocation),
            ),
          _Start(
            icon: Icons.playlist_add,
            title: words.playlistOwn,
            how: how ? words.playlistOwnHow : null,
            onTap: () => _create(context, ref),
          ),
          if (mine.isNotEmpty) ...[
            PlaylistHeading(words.playlistsTitle),
            _Few([for (final p in mine) _MyRow(p)]),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: PlaylistNote(words.playlistsOnDevice),
            ),
          ],
          if (topics.isNotEmpty || busy || failed) ...[
            PlaylistHeading(words.playlistsWithAi),
            if (busy)
              ListTile(
                leading: const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text(words.playlistBusyOn(isolated(on))),
                onTap: () => context.go(makePlaylistLocation),
              ),
            if (failed) const PlaylistsFailed(),
            _Few([for (final t in topics) TopicRow(t)]),
          ],
        ],
      ),
    );
  }
}

/// One of the two ways to make a playlist.
class _Start extends StatelessWidget {
  const _Start({
    required this.icon,
    required this.title,
    required this.how,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? how;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: Card.filled(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: how == null ? null : Text(how!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    ),
  );
}

/// The first of [rows], and the others on a tap.
class _Few extends StatefulWidget {
  const _Few(this.rows);

  final List<Widget> rows;

  static const _shown = 5;

  @override
  State<_Few> createState() => _FewState();
}

class _FewState extends State<_Few> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    // A button to show one more would take as much room as it.
    final all = _all || rows.length <= _Few._shown + 1;
    final shown = all ? rows : rows.sublist(0, _Few._shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, row) in shown.indexed)
          ListRow(last: i == shown.length - 1, child: row),
        if (!all)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(context.l10n.playlistsAllOf(rows.length)),
            ),
          ),
      ],
    );
  }
}

class _MyRow extends StatelessWidget {
  const _MyRow(this.playlist);

  final MyPlaylist playlist;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final place = playlist.place;
    return ListTile(
      leading: const Icon(Icons.queue_music),
      title: Text(
        directed(playlist.name),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        joinIsolated([
          ...myPlaylistSize(words, playlist),
          if (place > 0) words.playlistPlace(place + 1, playlist.items.length),
        ]),
      ),
      onTap: () => context.go(myPlaylistLocation(playlist.id)),
    );
  }
}

/// A topic with playlists that AI made.
class TopicRow extends ConsumerWidget {
  const TopicRow(this.topic, {super.key});

  final PlaylistTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final marks = ref.watch(playlistMarksProvider);
    final last = topic.playlists.first;
    final at = marks.placeIn(last);
    return ListTile(
      leading: const Icon(Icons.auto_awesome_outlined),
      title: Text(
        directed(topic.topic),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        joinIsolated([
          if (topic.playlists.length > 1)
            words.playlistsCount(topic.playlists.length),
          if (at > 0)
            words.playlistPartOf(at + 1, last.parts.length)
          else
            ...playlistSize(words, last),
          if (marks.heardAll(last)) words.playlistHeard,
        ]),
      ),
      onTap: () => context.go(playlistLocation(topic.id)),
    );
  }
}

class PlaylistsFailed extends ConsumerWidget {
  const PlaylistsFailed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: const Icon(Icons.cloud_off_outlined),
    title: Text(context.l10n.playlistsFailed),
    trailing: TextButton(
      onPressed: () => ref.invalidate(playlistsProvider),
      child: Text(context.l10n.retry),
    ),
  );
}
