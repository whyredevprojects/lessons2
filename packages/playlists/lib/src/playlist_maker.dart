import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';

/// How it stands with the playlist the listener asks AI for.
typedef PlaylistMaking = ({
  String topic,
  bool busy,
  PlaylistRefusal? refusal,

  /// The languages that nothing was found in.
  List<String>? none,
});

/// Asks for a playlist on a new topic. Apart from the page that shows it: the
/// listener can leave while it is made.
class PlaylistMaker extends Notifier<PlaylistMaking> {
  static const _nothing = (topic: '', busy: false, refusal: null, none: null);

  /// The last asked: one asked before it says nothing here any more, though
  /// what it made is in the list.
  int _asked = 0;

  @override
  PlaylistMaking build() {
    // Signed in since: what was refused before says nothing now.
    ref.listen(playlistSourceProvider, (_, _) => draft(state.topic));
    return _nothing;
  }

  /// A topic that isn't asked for yet.
  void draft(String topic) {
    if (state.busy) return;
    state = (topic: topic, busy: false, refusal: null, none: null);
  }

  /// The playlist that was made, and its topic; null when there is none, or
  /// another was asked for since.
  Future<({int id, PlaylistTopic topic})?> make(String topic) async {
    final asked = ++_asked;
    final languages = ref.read(playlistLanguagesProvider);
    state = (topic: topic, busy: true, refusal: null, none: null);
    PlaylistRefusal? refusal;
    ({int id, PlaylistTopic topic})? result;
    try {
      final (:made, topic: on) = await ref
          .read(playlistsProvider.notifier)
          .make(topic, languages);
      if (made != null && on != null) result = (id: made, topic: on);
    } on PlaylistRefused catch (e) {
      refusal = e.why;
    }
    if (!ref.mounted || asked != _asked) return null;
    state = result != null
        ? _nothing
        : (
            topic: topic,
            busy: false,
            refusal: refusal,
            none: refusal == null ? languages : null,
          );
    return result;
  }
}

final playlistMakerProvider = NotifierProvider<PlaylistMaker, PlaylistMaking>(
  PlaylistMaker.new,
);

/// Makes one on [topic] and opens it, or says that it is ready to whoever went
/// on to something else meanwhile.
Future<void> makePlaylist(
  BuildContext context,
  WidgetRef ref,
  String topic,
) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final words = context.l10n;
  final made = await ref.read(playlistMakerProvider.notifier).make(topic);
  final waiting =
      !router.routerDelegate.currentConfiguration.isEmpty &&
      router.state.matchedLocation == makePlaylistLocation;
  if (made != null) {
    final location = playlistLocation(made.topic.id, made.id);
    if (waiting) return router.go(location);
    _say(
      messenger,
      words.playlistReady(isolated(made.topic.topic)),
      words.view,
      () => router.go(location),
    );
  } else if (!waiting) {
    final now = container.read(playlistMakerProvider);
    if (now.busy || now.topic != topic) return;
    _say(
      messenger,
      words.playlistFailed,
      words.view,
      () => router.go(makePlaylistLocation),
    );
  }
}

void _say(
  ScaffoldMessengerState messenger,
  String text,
  String action,
  VoidCallback onAction,
) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(text),
      // With an action it would stay up until it is dismissed.
      persist: false,
      duration: const Duration(seconds: 8),
      action: SnackBarAction(label: action, onPressed: onAction),
    ),
  );
