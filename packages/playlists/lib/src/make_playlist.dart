import 'dart:async';

import 'package:app_shell/app_shell.dart' show LibraryConfig, MoreAiInterest;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'playlist.dart';
import 'playlist_maker.dart';
import 'playlist_providers.dart';
import 'playlist_routes.dart';
import 'playlist_words.dart';

/// Where a topic is named, for AI to make a playlist on.
class MakePlaylistPage extends ConsumerStatefulWidget {
  const MakePlaylistPage({super.key});

  @override
  ConsumerState<MakePlaylistPage> createState() => _MakePlaylistPageState();
}

class _MakePlaylistPageState extends ConsumerState<MakePlaylistPage> {
  late final _topic = TextEditingController(
    text: ref.read(playlistMakerProvider).topic,
  );

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  void _make() {
    final topic = _topic.text.trim();
    if (topic.length < 2) return;
    FocusScope.of(context).unfocus();
    // What they have isn't asked for again: that is "Make another" there.
    if (topicNamed(ref.read(playlistsProvider).value, topic) case final had?) {
      return context.go(playlistLocation(had.id));
    }
    unawaited(makePlaylist(context, ref, topic));
  }

  @override
  Widget build(BuildContext context) {
    // Asked for from the search while this page was open in its tab.
    ref.listen(playlistMakerProvider, (_, now) {
      if (now.topic.isNotEmpty && now.topic != _topic.text.trim()) {
        _topic.text = now.topic;
      }
    });
    final words = context.l10n;
    final theme = Theme.of(context);
    final source = ref.watch(playlistSourceProvider);
    final now = ref.watch(playlistMakerProvider);
    final languages = ref.watch(playlistLanguagesProvider);
    final signIn =
        !(source?.signedIn ?? false) || now.refusal == PlaylistRefusal.signIn;
    final said = switch (now) {
      (refusal: final why?, topic: _, busy: _, none: _) => refusalSaid(
        context,
        why,
      ),
      (none: final none?, topic: _, busy: _, refusal: _) => words.playlistNone(
        languagesNamed(words, none),
      ),
      _ => null,
    };
    return PlaylistsSurface(
      children: [
        PlaylistHeading(words.playlistAiTitle, large: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextField(
                controller: _topic,
                enabled: !now.busy,
                textInputAction: TextInputAction.done,
                onSubmitted: signIn ? null : (_) => _make(),
                decoration: InputDecoration(
                  labelText: words.playlistAbout,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (said != null)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(said),
                  ),
                ),
              if (now.refusal?.isTheirs ?? false) const MoreAiInterest(),
              if (now.busy)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        const LinearProgressIndicator(),
                        Text(words.playlistWaiting),
                      ],
                    ),
                  ),
                )
              else ...[
                const SizedBox(height: 12),
                Wrap(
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
                        onPressed: () => _topic.text = topic,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      words.playlistIn(languagesNamed(words, languages)),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if ((source?.languages.length ?? 0) > 1)
                      TextButton(
                        onPressed: () => chooseLanguages(context),
                        child: Text(words.change),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(
                    signIn ? words.playlistSignIn : words.playlistMake,
                  ),
                  onPressed: source == null
                      ? null
                      : signIn
                      ? () {
                          ref
                              .read(playlistMakerProvider.notifier)
                              .draft(_topic.text.trim());
                          source.signIn(context);
                        }
                      : _make,
                ),
                const SizedBox(height: 8),
                // Said before the tap that sends it, as the App Store asks.
                PlaylistNote(words.playlistMakeHow),
              ],
            ],
          ),
        ),
      ],
    );
  }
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
