import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:app_shell/app_shell.dart' show MoreAiInterest;
import 'package:app_shell/lecture_library.dart';
import 'package:class_search/class_search.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ui/ui.dart';

import 'my_playlist.dart';
import 'my_playlists.dart';
import 'playlist.dart';
import 'playlist_player.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';
import 'playlists_page.dart';

/// A topic: the playlist made last, or [playlistId], and the others.
class PlaylistPage extends ConsumerWidget {
  const PlaylistPage({required this.topicId, this.playlistId, super.key});

  final int topicId;
  final int? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget body;
    switch (ref.watch(playlistsProvider)) {
      case AsyncValue(value: final topics?):
        final topic = topics.where((t) => t.id == topicId).firstOrNull;
        if (topic == null) {
          body = Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.l10n.playlistGone),
            ),
          );
        } else {
          final playlist = topic.playlists.firstWhere(
            (p) => p.id == playlistId,
            orElse: () => topic.playlists.first,
          );
          body = _Playlist(topic, playlist, key: ValueKey(topic.id));
        }
      case AsyncValue(hasError: true):
        body = const Center(child: PlaylistsFailed());
      default:
        body = const Center(child: CircularProgressIndicator());
    }
    return Material(color: Theme.of(context).colorScheme.surface, child: body);
  }
}

enum _Action { export, report, delete, deleteTopic }

class _Playlist extends ConsumerStatefulWidget {
  const _Playlist(this.topic, this.playlist, {super.key});

  final PlaylistTopic topic;
  final Playlist playlist;

  @override
  ConsumerState<_Playlist> createState() => _PlaylistState();
}

class _PlaylistState extends ConsumerState<_Playlist> {
  bool _busy = false;
  PlaylistRefusal? _refusal;

  /// Asked for another, and there was none.
  bool _usedUp = false;

  PlaylistTopic get _topic => widget.topic;
  Playlist get _playlist => widget.playlist;

  void _play(Playlist playlist, [int from = 0]) => unawaited(
    ref
        .read(playlistPlayerProvider.notifier)
        .play(_topic, playlist, from: from),
  );

  Future<void> _another(List<String> languages) async {
    setState(() {
      _busy = true;
      _refusal = null;
      _usedUp = false;
    });
    try {
      final (:made, topic: _) = await ref
          .read(playlistsProvider.notifier)
          .make(_topic.topic, languages);
      if (!mounted) return;
      if (made != null) {
        context.go(playlistLocation(_topic.id, made));
      } else {
        _usedUp = true;
      }
    } on PlaylistRefused catch (e) {
      _refusal = e.why;
    }
    if (mounted) setState(() => _busy = false);
  }

  void _say(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _delete({required bool all}) async {
    final words = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          all
              ? words.playlistDeleteTopicQuestion
              : words.playlistDeleteQuestion,
        ),
        content: Text(words.playlistDeleteDetail),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(words.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(words.delete),
          ),
        ],
      ),
    );
    if (!(sure ?? false) || !mounted) return;
    final last = all || _topic.playlists.length == 1;
    final router = GoRouter.of(context);
    final done = await ref
        .read(playlistsProvider.notifier)
        .delete(id: all ? null : _playlist.id, topic: all ? _topic.id : null);
    if (!mounted && !done) return;
    if (!done) return _say(words.historyDeleteFailed);
    if (mounted) _say(words.historyDeleted);
    router.go(last ? playlistsLocation : playlistLocation(_topic.id));
  }

  /// A file with everything that says what the playlist is.
  Future<void> _export(BuildContext button) async {
    final box = context.findRenderObject() as RenderBox?;
    final source = ref.read(playlistSourceProvider)!;
    final json = const JsonEncoder.withIndent('  ').convert({
      'topic': _topic.topic,
      'playlist': _playlist.number,
      'made': _playlist.at.toUtc().toIso8601String(),
      'languages': _playlist.languages,
      'chosen_by': 'AI, from AI notes on the classes',
      'parts': [
        for (final p in _playlist.parts)
          {
            'title': p.title,
            'class': p.lecture?.title,
            'teacher': p.lecture?.subtitle,
            'language': p.language,
            'recording': p.classId,
            'start_seconds': p.start.inSeconds,
            'end_seconds': p.end.inSeconds,
            'page': '${source.classPage(p.classId, p.start)}',
          },
      ],
    });
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(utf8.encode(json), mimeType: 'application/json'),
          ],
          fileNameOverrides: ['playlist-${_playlist.id}.json'],
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & const Size(1, 1),
        ),
      );
    } on Object {
      if (mounted) _say(context.l10n.playlistFailed);
    }
  }

  Future<void> _report() async {
    final words = context.l10n;
    final ok = await ref.read(playlistSourceProvider)!.report(_playlist.id);
    if (mounted) _say(ok ? words.playlistReported : words.answerReportFailed);
  }

  /// A copy among the listener's own, which then goes its own way.
  void _save() {
    final router = GoRouter.of(context);
    final copy = ref
        .read(myPlaylistsProvider.notifier)
        .create(
          _topic.topic,
          items: [for (final p in _playlist.parts) MyItem.part(p)],
          from: _playlist.id,
        );
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.playlistSaved),
          persist: false,
          action: SnackBarAction(
            label: context.l10n.view,
            onPressed: () => router.go(myPlaylistLocation(copy.id)),
          ),
        ),
      );
  }

  Widget _menu(AppLocalizations words) => PopupMenuButton<_Action>(
    tooltip: words.moreActions,
    onSelected: (action) => switch (action) {
      _Action.export => _export(context),
      _Action.report => _report(),
      _Action.delete => _delete(all: false),
      _Action.deleteTopic => _delete(all: true),
    },
    itemBuilder: (_) => [
      PopupMenuItem(value: _Action.export, child: Text(words.playlistExport)),
      PopupMenuItem(value: _Action.report, child: Text(words.playlistReport)),
      PopupMenuItem(value: _Action.delete, child: Text(words.playlistDelete)),
      if (_topic.playlists.length > 1)
        PopupMenuItem(
          value: _Action.deleteTopic,
          child: Text(words.playlistDeleteTopic),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final marks = ref.watch(playlistMarksProvider);
    // The part that plays now, by its place in this playlist.
    final playing = ref.watch(
      playbackProvider.select(
        (s) => switch (s.part) {
          PlayingPart(list: final PlaylistParts list, :final index)
              when list.playlist.id == _playlist.id =>
            (list.places[index], s.isPlaying),
          _ => null,
        },
      ),
    );
    final place = marks.placeIn(_playlist);
    final saved = ref
        .watch(myPlaylistsProvider)
        .where((p) => p.from == _playlist.id)
        .firstOrNull;
    final others = [
      for (final p in _topic.playlists)
        if (p.id != _playlist.id) p,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    directed(_topic.topic),
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ),
              _menu(words),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                joinIsolated([
                  if (_topic.playlists.length > 1)
                    words.playlistNumber(_playlist.number),
                  words.playlistParts(_playlist.parts.length),
                  formatLength(words, _playlist.seconds),
                  languagesNamed(words, _playlist.languages),
                ]),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    icon: Icon(
                      playing?.$2 ?? false ? Icons.pause : Icons.play_arrow,
                    ),
                    label: Text(
                      playing != null
                          ? (playing.$2 ? words.pause : words.play)
                          : place > 0
                          ? words.playlistGoOn(place + 1)
                          : words.play,
                    ),
                    onPressed: _playlist.parts.any((p) => p.playable)
                        ? () {
                            final player = ref.read(playbackProvider.notifier);
                            if (playing == null || player.atEnd) {
                              return _play(_playlist, place);
                            }
                            unawaited(
                              playing.$2 ? player.pause() : player.play(),
                            );
                          }
                        : null,
                  ),
                  OutlinedButton.icon(
                    icon: _busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh),
                    label: Text(words.playlistAnother),
                    onPressed: _busy ? null : () => _another(_topic.languages),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (_busy)
                Semantics(
                  liveRegion: true,
                  child: PlaylistNote(words.playlistWaitingHere),
                )
              else
                PlaylistNote(words.playlistAnotherHow),
              if (_refusal case final why?)
                if (refusalSaid(context, why) case final said?)
                  Semantics(
                    liveRegion: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(said),
                    ),
                  ),
              if (_refusal?.isTheirs ?? false) const MoreAiInterest(),
              if (_usedUp) _usedUpCard(words),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                icon: Icon(
                  saved == null
                      ? Icons.bookmark_add_outlined
                      : Icons.bookmark_added,
                ),
                label: Text(
                  saved == null ? words.playlistSave : words.playlistIsSaved,
                ),
                onPressed: saved == null
                    ? _save
                    : () => context.go(myPlaylistLocation(saved.id)),
              ),
              ShareAnswer(
                question: _topic.topic,
                link: _playlist.link,
                share: () =>
                    ref.read(playlistSourceProvider)!.share(_playlist.id),
                unshare: () =>
                    ref.read(playlistSourceProvider)!.unshare(_playlist.id),
                onLink: (link) => ref
                    .read(playlistsProvider.notifier)
                    .linked(_playlist.id, link),
                words: ShareWords(
                  share: words.playlistShare,
                  question: words.playlistShareQuestion,
                  details: [
                    words.playlistShareDetail,
                    words.playlistSharePrivate,
                  ],
                  public: words.playlistPublic,
                  takeDownQuestion: words.playlistTakeDownQuestion,
                  takeDownDetail: words.playlistTakeDownDetail,
                ),
              ),
              PlaylistNote(words.playlistNote),
            ],
          ),
        ),
        for (final (i, part) in _playlist.parts.indexed)
          ListRow(
            last: i == _playlist.parts.length - 1,
            child: _PartRow(
              part,
              number: i + 1,
              playing: playing?.$1 == i,
              heard: marks.heard.contains(part.key),
              onPlay: () => _play(_playlist, i),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: PlaylistNote(switch (_topic.more) {
            final more? => words.playlistMoreFound(more),
            null => words.playlistUsedUpWhy,
          }),
        ),
        if (others.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Semantics(
              header: true,
              child: Text(
                words.playlistOthers,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          for (final p in others)
            ListRow(
              last: p == others.last,
              child: ListTile(
                title: Text(words.playlistNumber(p.number)),
                subtitle: Text(
                  joinIsolated([
                    MaterialLocalizations.of(context).formatMediumDate(p.at),
                    ...playlistSize(words, p),
                    if (marks.heardAll(p)) words.playlistHeard,
                    if (p.link != null) words.answerPublicTag,
                  ]),
                ),
                onTap: () => context.go(playlistLocation(_topic.id, p.id)),
              ),
            ),
        ],
      ],
    );
  }

  Widget _usedUpCard(AppLocalizations words) {
    final missing = [
      for (final l in ref.read(playlistSourceProvider)?.languages ?? const [])
        if (!_topic.languages.contains(l)) l as String,
    ];
    return Semantics(
      liveRegion: true,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                words.playlistUsedUp(languagesNamed(words, _topic.languages)),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Text(words.playlistUsedUpWhy),
              for (final l in missing)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _another([..._topic.languages, l]),
                  child: Text(words.playlistAddLanguage(words.languageName(l))),
                ),
              if (_topic.playlists.last.id != _playlist.id)
                TextButton(
                  onPressed: () => _play(_topic.playlists.last),
                  child: Text(words.playlistFirstAgain),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PartRow extends ConsumerWidget {
  const _PartRow(
    this.part, {
    required this.number,
    required this.playing,
    required this.heard,
    required this.onPlay,
  });

  final PlaylistPart part;
  final int number;
  final bool playing;
  final bool heard;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final lecture = part.lecture;
    final language = words.languageName(part.language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          selected: playing,
          enabled: part.playable,
          leading: playing
              ? const Icon(Icons.graphic_eq)
              : Text('$number', style: Theme.of(context).textTheme.titleMedium),
          title: Text(directed(part.title)),
          subtitle: Text(
            joinIsolated([
              ?lecture?.subtitle,
              // The teacher's line has the class's language in some apps.
              if (!(lecture?.subtitle?.contains(language) ?? false)) language,
              ltr(clockTime(part.length)),
              if (heard) words.playlistPartHeard,
            ]),
          ),
          trailing: lecture == null
              ? null
              : IconButton(
                  tooltip: words.playlistOpenClass,
                  icon: const Icon(Icons.open_in_new),
                  onPressed: () =>
                      navigateToTarget(context, UserTarget.lecture(lecture.id)),
                ),
          onTap: part.playable ? onPlay : null,
        ),
        if (playing)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 48),
            child: TextButton(
              onPressed: () => unawaited(
                ref.read(playbackProvider.notifier).keepListening(),
              ),
              child: Text(words.playlistKeepListening),
            ),
          ),
      ],
    );
  }
}
