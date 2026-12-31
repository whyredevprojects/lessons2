import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// Under the empty search box: the last topics, or some to begin with.
class YourPlaylists extends ConsumerWidget {
  const YourPlaylists({required this.onTopic, super.key});

  /// Searches a topic.
  final ValueChanged<String> onTopic;

  static const _few = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(playlistSourceProvider) == null) {
      return const SizedBox.shrink();
    }
    final words = context.l10n;
    final topics = ref.watch(playlistsProvider).value ?? const [];
    final offered = ref.watch(answersNowProvider).value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (topics.isNotEmpty) ...[
          _Heading(words.playlistsTitle),
          for (final t in topics.take(_few)) TopicRow(t),
          if (topics.length > _few)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton(
                onPressed: () => context.go(playlistsLocation),
                child: Text(words.playlistsAll(topics.length)),
              ),
            ),
        ],
        if (offered) ...[
          _Heading(words.playlistHear),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final topic in [
                  words.playlistTopicParsha,
                  words.playlistTopicJoy,
                  words.playlistTopicDavening,
                  words.playlistTopicTrust,
                  words.playlistTopicHumility,
                ])
                  ActionChip(
                    label: Text(topic),
                    onPressed: () => onTopic(topic),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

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
      leading: const Icon(Icons.queue_music),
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
            playlistSize(words, last),
          if (marks.heardAll(last)) words.playlistHeard,
        ]),
      ),
      onTap: () => context.go(playlistLocation(topic.id)),
    );
  }
}

/// All of them.
class PlaylistsPage extends ConsumerWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: switch (ref.watch(playlistsProvider)) {
        AsyncValue(value: final topics?) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            _Heading(words.playlistsTitle),
            if (topics.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: PlaylistNote(words.playlistsEmpty),
              ),
            for (final t in topics) TopicRow(t),
          ],
        ),
        AsyncValue(hasError: true) => const PlaylistsFailed(),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class PlaylistsFailed extends ConsumerWidget {
  const PlaylistsFailed({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: ListTile(
      leading: const Icon(Icons.cloud_off_outlined),
      title: Text(context.l10n.playlistsFailed),
      trailing: TextButton(
        onPressed: () => ref.invalidate(playlistsProvider),
        child: Text(context.l10n.retry),
      ),
    ),
  );
}
