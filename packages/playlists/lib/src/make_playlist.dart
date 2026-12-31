import 'package:app_shell/app_shell.dart' show LibraryConfig;
import 'package:class_search/class_search.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// "Make a playlist" on what was searched, under "Answer with AI". Like it,
/// it isn't there where the server has none, and asks nothing without a tap.
class MakePlaylist extends ConsumerStatefulWidget {
  MakePlaylist(this.topic, this.meant) : super(key: ValueKey(topic));

  final String topic;

  /// What the server takes the topic to mean, where that depends on the day:
  /// "Parshas Shemos", under which it makes and keeps the playlist.
  final String? meant;

  @override
  ConsumerState<MakePlaylist> createState() => _MakePlaylistState();
}

class _MakePlaylistState extends ConsumerState<MakePlaylist> {
  bool _busy = false;
  PlaylistRefusal? _refusal;

  /// The languages that nothing was found in.
  List<String>? _none;

  Future<void> _make() async {
    final languages = ref.read(playlistLanguagesProvider);
    setState(() {
      _busy = true;
      _refusal = null;
      _none = null;
    });
    try {
      final (:made, :topic) = await ref
          .read(playlistsProvider.notifier)
          .make(widget.topic, languages);
      if (!mounted) return;
      if (topic != null && made != null) {
        context.go(playlistLocation(topic.id, made));
      } else {
        _none = languages;
      }
    } on PlaylistRefused catch (e) {
      _refusal = e.why;
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final source = ref.watch(playlistSourceProvider);
    // Signed in since: what was refused before says nothing now.
    ref.listen(playlistSourceProvider, (_, _) {
      setState(() => _refusal = null);
    });
    final topics = ref.watch(playlistsProvider).value;
    final had =
        topicNamed(topics, widget.topic) ??
        switch (widget.meant) {
          final meant? => topicNamed(topics, meant),
          null => null,
        };
    if (source == null) return const SizedBox.shrink();
    if (had == null && ref.watch(answersNowProvider).value == null) {
      return const SizedBox.shrink();
    }
    final words = context.l10n;
    final languages = ref.watch(playlistLanguagesProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (had != null)
            OutlinedButton.icon(
              icon: const Icon(Icons.queue_music),
              label: Text(words.playlistOpen),
              onPressed: () => context.go(playlistLocation(had.id)),
            )
          else if (!source.signedIn || _refusal == PlaylistRefusal.signIn)
            OutlinedButton.icon(
              icon: const Icon(Icons.queue_music),
              label: Text(words.playlistSignIn),
              onPressed: () => source.signIn(context),
            )
          else ...[
            OutlinedButton.icon(
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.queue_music),
              label: Text(_busy ? words.playlistBusy : words.playlistMake),
              onPressed: _busy ? null : _make,
            ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                PlaylistNote(
                  words.playlistIn(languagesNamed(words, languages)),
                ),
                if (source.languages.length > 1)
                  TextButton(
                    onPressed: _busy ? null : () => chooseLanguages(context),
                    child: Text(words.change),
                  ),
              ],
            ),
            PlaylistNote(words.playlistMakeHow),
          ],
          if (_refusal case final why?)
            if (refusalSaid(context, why) case final said?)
              Semantics(liveRegion: true, child: _Said(said)),
          if (_none case final none?)
            Semantics(
              liveRegion: true,
              child: _Said(words.playlistNone(languagesNamed(words, none))),
            ),
        ],
      ),
    );
  }
}

class _Said extends StatelessWidget {
  const _Said(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(text),
  );
}

/// Which languages the next new playlist is in. It leaves the filter of the
/// whole library ([LibraryConfig.classLanguages]) alone.
Future<void> chooseLanguages(BuildContext context) => showDialog<void>(
  context: context,
  builder: (_) => const _LanguagesDialog(),
);

class _LanguagesDialog extends ConsumerWidget {
  const _LanguagesDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final all = ref.watch(playlistSourceProvider)?.languages ?? const [];
    final chosen = ref.watch(playlistLanguagesProvider);
    return AlertDialog(
      scrollable: true,
      title: Text(words.classLanguages),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in all)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(words.languageName(code)),
              value: chosen.contains(code),
              onChanged: chosen.length == 1 && chosen.contains(code)
                  ? null
                  : (on) =>
                        ref.read(playlistLanguagesProvider.notifier).choose([
                          for (final l in all)
                            if (l == code ? on! : chosen.contains(l)) l,
                        ]),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.close),
        ),
      ],
    );
  }
}
