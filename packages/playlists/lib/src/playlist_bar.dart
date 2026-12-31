import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist_player.dart';

/// "Back to Joy, part 5", under the mini player while the class of a part goes
/// on past it. For `LibraryConfig.underMiniPlayer`.
class BackToPlaylistBar extends ConsumerWidget {
  const BackToPlaylistBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(playlistPlayerProvider);
    if (waiting == null) return const SizedBox.shrink();
    final (:list, :index) = waiting;
    final next = index + 1 < list.parts.length ? index + 1 : index;
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.queue_music),
        title: Text(
          context.l10n.playlistBack(isolated(list.title), next + 1),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () =>
            unawaited(ref.read(playlistPlayerProvider.notifier).goBack()),
      ),
    );
  }
}
