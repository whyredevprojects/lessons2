import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'my_playlist.dart';
import 'my_playlists.dart';
import 'playlist.dart';
import 'playlist_player.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// One of the listener's own playlists.
class MyPlaylistPage extends ConsumerStatefulWidget {
  const MyPlaylistPage(this.id, {super.key});

  final String id;

  @override
  ConsumerState<MyPlaylistPage> createState() => _MyPlaylistPageState();
}

enum _Action { edit, rename, report, delete }

class _MyPlaylistPageState extends ConsumerState<MyPlaylistPage> {
  bool _editing = false;

  MyPlaylists get _mine => ref.read(myPlaylistsProvider.notifier);

  void _say(String text, {SnackBarAction? action}) =>
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(text), persist: false, action: action),
        );

  Future<void> _play(MyPlaylist list, int from) async {
    final words = context.l10n;
    final played = await ref
        .read(playlistPlayerProvider.notifier)
        .playMine(list, from: from);
    if (!played && mounted) _say(words.playlistNotHere);
  }

  void _remove(MyPlaylist list, int index) {
    final items = [...list.items]..removeAt(index);
    _mine.change(list.id, items: items);
    _say(
      context.l10n.playlistRemoved,
      action: SnackBarAction(
        label: context.l10n.undo,
        onPressed: () => _mine.change(list.id, items: list.items),
      ),
    );
  }

  Future<void> _rename(MyPlaylist list) async {
    final words = context.l10n;
    final name = await askPlaylistName(
      context,
      title: words.renameGoal,
      action: words.save,
      name: list.name,
    );
    if (name != null && mounted) _mine.change(list.id, name: name);
  }

  Future<void> _delete(MyPlaylist list) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.playlistDeleteQuestion),
        content: Text(context.l10n.playlistOwnDeleteDetail),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (!(sure ?? false) || !mounted) return;
    final mine = _mine;
    context.go(playlistsLocation);
    mine.delete(list.id);
  }

  Future<void> _report(int id) async {
    final words = context.l10n;
    final ok = await ref.read(playlistSourceProvider)?.report(id) ?? false;
    if (mounted) _say(ok ? words.playlistReported : words.answerReportFailed);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final list = ref
        .watch(myPlaylistsProvider)
        .where((p) => p.id == widget.id)
        .firstOrNull;
    if (list == null) {
      return Material(
        color: Theme.of(context).colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(words.playlistGone),
              TextButton(
                onPressed: () => context.go(playlistsLocation),
                child: Text(words.playlistsTab),
              ),
            ],
          ),
        ),
      );
    }
    final playing = ref.watch(
      playbackProvider.select(
        (s) => switch (s.part) {
          PlayingPart(list: final MyParts parts, :final index)
              when parts.playlistId == list.id =>
            (parts.items[index].$1.key, s.isPlaying),
          _ => null,
        },
      ),
    );
    final editing = _editing && list.items.isNotEmpty;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: LayoutBuilder(
        builder: (context, box) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(
                vertical: 12,
                horizontal: box.maxWidth > PlaylistsSurface.maxWidth
                    ? (box.maxWidth - PlaylistsSurface.maxWidth) / 2
                    : 0,
              ),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(
                    child: _head(context, list, playing, editing: editing),
                  ),
                  if (editing)
                    SliverReorderableList(
                      itemCount: list.items.length,
                      onReorderItem: (from, to) {
                        final items = [...list.items];
                        items.insert(to, items.removeAt(from));
                        _mine.change(list.id, items: items);
                      },
                      itemBuilder: (context, i) => Material(
                        key: ValueKey(list.items[i].key),
                        color: Theme.of(context).colorScheme.surface,
                        child: ListRow(
                          last: i == list.items.length - 1,
                          child: _ItemRow(
                            list.items[i],
                            number: i + 1,
                            playing: false,
                            onRemove: () => _remove(list, i),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList.builder(
                      itemCount: list.items.length,
                      itemBuilder: (context, i) => ListRow(
                        last: i == list.items.length - 1,
                        child: _ItemRow(
                          list.items[i],
                          number: i + 1,
                          playing: playing?.$1 == list.items[i].key,
                          onPlay: () => _play(list, i),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _head(
    BuildContext context,
    MyPlaylist list,
    (String, bool)? playing, {
    required bool editing,
  }) {
    final words = context.l10n;
    final place = list.place;
    final runs = playing?.$2 ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    directed(list.name),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
              _menu(words, list),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(joinIsolated(myPlaylistSize(words, list))),
              const SizedBox(height: 12),
              if (list.items.isEmpty) ...[
                Text(words.playlistOwnEmpty),
                const SizedBox(height: 12),
              ],
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  if (editing)
                    FilledButton(
                      onPressed: () => setState(() => _editing = false),
                      child: Text(words.playlistEditDone),
                    )
                  else ...[
                    if (list.items.isNotEmpty)
                      FilledButton.icon(
                        icon: Icon(runs ? Icons.pause : Icons.play_arrow),
                        label: Text(
                          runs
                              ? words.pause
                              : playing == null && place > 0
                              ? words.playlistGoOnAt(
                                  place + 1,
                                  list.items.length,
                                )
                              : words.play,
                        ),
                        onPressed: () {
                          final player = ref.read(playbackProvider.notifier);
                          if (playing == null || player.atEnd) {
                            unawaited(_play(list, place));
                          } else {
                            unawaited(runs ? player.pause() : player.play());
                          }
                        },
                      ),
                    // To the library, whose pages have "Add to playlist".
                    OutlinedButton.icon(
                      icon: const Icon(Icons.add),
                      label: Text(words.playlistAddClasses),
                      onPressed: () => context.go(LibraryPaths.home),
                    ),
                  ],
                ],
              ),
              if (list.items.any((i) => i.isPart))
                PlaylistNote(words.playlistNote),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menu(
    AppLocalizations words,
    MyPlaylist list,
  ) => PopupMenuButton<_Action>(
    tooltip: words.moreActions,
    onSelected: (action) => switch (action) {
      _Action.edit => setState(() => _editing = true),
      _Action.rename => _rename(list),
      _Action.report => _report(list.from!),
      _Action.delete => _delete(list),
    },
    itemBuilder: (_) => [
      if (list.items.isNotEmpty)
        PopupMenuItem(value: _Action.edit, child: Text(words.playlistEdit)),
      PopupMenuItem(value: _Action.rename, child: Text(words.renameGoal)),
      if (list.from != null &&
          (ref.read(playlistSourceProvider)?.signedIn ?? false))
        PopupMenuItem(value: _Action.report, child: Text(words.playlistReport)),
      PopupMenuItem(value: _Action.delete, child: Text(words.playlistDelete)),
    ],
  );
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow(
    this.item, {
    required this.number,
    required this.playing,
    this.onPlay,
    this.onRemove,
  });

  final MyItem item;
  final int number;
  final bool playing;
  final VoidCallback? onPlay;

  /// While the list is edited.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final found = ref.watch(lectureProvider(item.classId));
    final lecture = found.value;
    final missing = lecture == null && found.hasError;
    final onRemove = this.onRemove;
    return ListTile(
      selected: playing,
      enabled: !missing || onRemove != null,
      leading: onRemove != null
          ? IconButton(
              tooltip: words.remove,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: onRemove,
            )
          : playing
          ? const Icon(Icons.graphic_eq)
          : Text('$number', style: Theme.of(context).textTheme.titleMedium),
      title: Text(
        directed(
          item.title ??
              lecture?.title ??
              (missing ? words.playlistNotHere : '…'),
        ),
      ),
      subtitle: Text(
        joinIsolated([
          ?lecture?.subtitle,
          ltr(clockTime(Duration(seconds: item.seconds))),
        ]),
      ),
      trailing: onRemove != null
          ? ReorderableDragStartListener(
              index: number - 1,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  Icons.drag_handle,
                  semanticLabel: words.playlistMove,
                ),
              ),
            )
          : lecture == null
          ? null
          : IconButton(
              tooltip: words.playlistOpenClass,
              icon: const Icon(Icons.open_in_new),
              onPressed: () =>
                  navigateToTarget(context, UserTarget.lecture(item.classId)),
            ),
      onTap: missing ? null : onPlay,
    );
  }
}
