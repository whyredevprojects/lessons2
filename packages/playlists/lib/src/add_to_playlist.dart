import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show formatLength;

import 'my_playlist.dart';
import 'my_playlists.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// "Add to playlist", for `LibraryConfig.itemsActions`: a class, several
/// picked from a page, or all of a page. They are added as they are now: a
/// playlist doesn't follow the page they came from, as a goal does.
class AddToPlaylistAction extends ItemsAction {
  const AddToPlaylistAction();

  @override
  IconData get icon => Icons.playlist_add;

  @override
  String label(
    AppLocalizations words, {
    bool ofPage = false,
    bool on = false,
  }) => words.playlistAddTo;

  @override
  Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    List<UserTarget> targets, {
    required UserTarget page,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final words = context.l10n;
    // The page's ref may be gone before the classes are found.
    final draft = _draft(
      ProviderScope.containerOf(context, listen: false),
      targets,
      page,
    );
    final result = await showModalBottomSheet<({MyPlaylist to, bool added})>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _AddSheet(draft),
    );
    if (result == null) return false;
    final (:to, :added) = result;
    final name = isolated(to.name);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? words.playlistAdded(name) : words.playlistAlready(name),
          ),
          // With an action it would stay up until it is dismissed.
          persist: false,
          action: SnackBarAction(
            label: words.view,
            onPressed: () => router.go(myPlaylistLocation(to.id)),
          ),
        ),
      );
    return true;
  }

  static Future<_Draft> _draft(
    ProviderContainer ref,
    List<UserTarget> targets,
    UserTarget page,
  ) async {
    final under = ref.read(playlistClassesUnderProvider);
    // Named after the one thing it is of, or the page several are from.
    final (crumbs, found) = await (
      ref.read(
        breadcrumbsProvider(targets.length == 1 ? targets.single : page).future,
      ),
      Future.wait([for (final t in targets) under(t)]),
    ).wait;
    return (
      name: crumbs.lastOrNull?.target.title ?? '',
      items: [
        for (final classes in found)
          for (final c in classes) MyItem.whole(c.id, seconds: c.seconds),
      ],
    );
  }
}

typedef _Draft = ({String name, List<MyItem> items});

class _AddSheet extends ConsumerStatefulWidget {
  const _AddSheet(this.draft);

  final Future<_Draft> draft;

  @override
  ConsumerState<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends ConsumerState<_AddSheet> {
  /// More than this is a page picked by mistake, or a library.
  static const _most = 200;

  final _name = TextEditingController();
  bool _naming = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _close(MyPlaylist to, {required bool added}) =>
      Navigator.of(context).pop((to: to, added: added));

  void _create(_Draft draft) {
    final name = _name.text.trim();
    _close(
      ref
          .read(myPlaylistsProvider.notifier)
          .create(name.isEmpty ? draft.name : name, items: draft.items),
      added: true,
    );
  }

  void _startNaming(_Draft draft) {
    _name
      ..text = draft.name
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: draft.name.length,
      );
    setState(() => _naming = true);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: widget.draft,
    builder: (context, found) {
      final words = context.l10n;
      final draft = found.data;
      if (draft != null &&
          draft.items.isNotEmpty &&
          draft.items.length <= _most) {
        return _choose(context, draft);
      }
      return Container(
        constraints: const BoxConstraints(minHeight: 160),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        alignment: Alignment.center,
        child: found.hasError || (draft?.items.isEmpty ?? false)
            ? Text(words.playlistNothingToAdd)
            : draft != null
            ? Text(
                words.playlistTooMany(draft.items.length),
                textAlign: TextAlign.center,
              )
            : const CircularProgressIndicator(),
      );
    },
  );

  Widget _choose(BuildContext context, _Draft draft) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final mine = ref.watch(myPlaylistsProvider);
    final naming = _naming || mine.isEmpty;
    if (mine.isEmpty && !_naming && _name.text.isEmpty) _name.text = draft.name;
    final seconds = draft.items.fold(0, (sum, i) => sum + i.seconds);
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(words.playlistAddTo, style: theme.textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(
              joinIsolated([
                words.classCount(draft.items.length),
                if (seconds > 0) formatLength(words, seconds),
              ]),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (naming)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  TextField(
                    controller: _name,
                    autofocus: _naming,
                    decoration: InputDecoration(
                      labelText: words.playlistNew,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _create(draft),
                  ),
                  FilledButton(
                    onPressed: () => _create(draft),
                    child: Text(words.playlistCreate),
                  ),
                ],
              ),
            )
          else
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Icons.add),
              title: Text(words.playlistNew),
              onTap: () => _startNaming(draft),
            ),
          for (final p in mine)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Icons.queue_music),
              title: Text(directed(p.name)),
              subtitle: Text(joinIsolated(myPlaylistSize(words, p))),
              onTap: () => _close(
                p,
                added:
                    ref
                        .read(myPlaylistsProvider.notifier)
                        .add(p.id, draft.items) >
                    0,
              ),
            ),
        ],
      ),
    );
  }
}
