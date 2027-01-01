import 'dart:async';

import 'package:app_shell/app_shell.dart' show MoreAiInterest;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';
import 'package:ui/ui.dart' show TestKeys;

import 'chooser.dart';
import 'look_over.dart';
import 'making.dart';

/// Where AI is asked for a goal, and then what it chose.
class AiGoalPage extends ConsumerWidget {
  const AiGoalPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(goalMakingProvider.select((m) => m.chosen));
    return KeyedSubtree(
      key: TestKeys.page('ai-goal'),
      child: chosen == null
          ? const _Ask()
          : LookOver(chosen, key: ObjectKey(chosen)),
    );
  }
}

class _Ask extends ConsumerStatefulWidget {
  const _Ask();

  @override
  ConsumerState<_Ask> createState() => _AskState();
}

class _AskState extends ConsumerState<_Ask> {
  late final _topic = TextEditingController(
    text: ref.read(goalMakingProvider).topic,
  );

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  void _find() {
    final chooser = ref.read(goalChooserProvider);
    ref.read(goalMakingProvider.notifier).draft(topic: _topic.text.trim());
    if (!chooser.signedIn) return chooser.signIn(context);
    if (_topic.text.trim().length < 2) return;
    FocusScope.of(context).unfocus();
    unawaited(findClasses(context, ref));
  }

  String? _refused(PlaylistRefusal why) {
    final words = context.l10n;
    if (backWhen(context, why) case final back?) {
      return why.isTheirs
          ? words.goalAiYoursUsedUp(back)
          : words.goalAiBudgetUsedUp(back);
    }
    return switch (why) {
      PlaylistRefusal.signIn => null,
      PlaylistRefusal.short || PlaylistRefusal.topic => words.goalAiRefused,
      PlaylistRefusal.help => words.playlistHelp,
      _ => words.goalAiFailed,
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final now = ref.watch(goalMakingProvider);
    final making = ref.read(goalMakingProvider.notifier);
    final chooser = ref.watch(goalChooserProvider);
    final languages = ref.watch(playlistLanguagesProvider);
    final said = switch (now.refusal) {
      final why? => _refused(why),
      null => null,
    };
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 4),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );
    return PlaylistsSurface(
      children: [
        PlaylistHeading(words.goalWithAi, large: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(words.goalAiHow),
              const SizedBox(height: 16),
              TextField(
                controller: _topic,
                enabled: !now.busy,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: words.goalAiAbout,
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
                        Text(words.goalAiWaiting),
                        OutlinedButton(
                          onPressed: making.again,
                          child: Text(words.cancel),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                heading(words.goalAiLevel),
                RadioGroup<GoalLevel>(
                  groupValue: now.level,
                  onChanged: (level) => making.draft(level: level),
                  child: Column(
                    children: [
                      for (final level in GoalLevel.values)
                        RadioListTile<GoalLevel>(
                          contentPadding: EdgeInsets.zero,
                          value: level,
                          title: Text(switch (level) {
                            GoalLevel.beginning => words.goalAiBeginning,
                            GoalLevel.some => words.goalAiSome,
                            GoalLevel.depth => words.goalAiDepth,
                          }),
                        ),
                    ],
                  ),
                ),
                if (chooser.languages.length > 1) ...[
                  heading(words.goalAiIn),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final code in chooser.languages)
                        FilterChip(
                          label: Text(words.languageName(code)),
                          selected: languages.contains(code),
                          // The last one stays on.
                          onSelected:
                              languages.length == 1 && languages.contains(code)
                              ? (_) {}
                              : (on) => ref
                                    .read(playlistLanguagesProvider.notifier)
                                    .choose([
                                      for (final l in chooser.languages)
                                        if (l == code
                                            ? on
                                            : languages.contains(l))
                                          l,
                                    ]),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton.icon(
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(
                    chooser.signedIn ? words.goalAiFind : words.goalAiSignIn,
                  ),
                  onPressed: _find,
                ),
                const SizedBox(height: 8),
                // Said before the tap that sends it, as the App Store asks.
                PlaylistNote(words.goalAiSent),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
