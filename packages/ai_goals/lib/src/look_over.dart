import 'dart:async';

import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';
import 'package:ui/ui.dart' show ListRow;

import 'chooser.dart';
import 'making.dart';

/// What AI chose, to look over: it is a goal only once the listener sets it.
class LookOver extends ConsumerStatefulWidget {
  const LookOver(this.chosen, {super.key});

  final ChosenGoal chosen;

  @override
  ConsumerState<LookOver> createState() => _LookOverState();
}

class _LookOverState extends ConsumerState<LookOver> {
  late final _name = TextEditingController(text: widget.chosen.wish.topic);
  late final _kept = {...widget.chosen.classes};

  /// So few that it says so, and offers to look further.
  static const _few = 3;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _set() async {
    final kept = [
      for (final c in widget.chosen.classes)
        if (_kept.contains(c)) c,
    ];
    final router = GoRouter.of(context);
    final making = ref.read(goalMakingProvider.notifier);
    final name = _name.text.trim();
    final goal = await ref
        .read(goalsProvider.notifier)
        .add(
          name: name.isEmpty ? widget.chosen.wish.topic : name,
          kind: ClassGoals.kindId,
          items: [
            for (final c in kept)
              for (final l in c.lectures)
                GoalItem(l.id, seconds: l.durationSeconds.round()),
          ],
          groups: [
            for (final c in kept)
              if (c.lectures.length > 1)
                GoalGroup(c.title, ids: [for (final l in c.lectures) l.id]),
          ],
          byAi: true,
        );
    router.go(goalLocation(goal.id));
    making.clear();
  }

  void _find({GoalLevel? level, List<String>? languages}) {
    if (languages != null) {
      ref.read(playlistLanguagesProvider.notifier).choose(languages);
    }
    final making = ref.read(goalMakingProvider.notifier)..again();
    if (level != null) making.draft(level: level);
    unawaited(findClasses(context, ref));
  }

  Future<void> _report() async {
    final messenger = ScaffoldMessenger.of(context);
    final words = context.l10n;
    final done = await ref.read(goalChooserProvider).report(widget.chosen);
    messenger.showSnackBar(
      SnackBar(
        content: Text(done ? words.playlistReported : words.goalAiFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final chosen = widget.chosen;
    final wish = chosen.wish;
    final asked = languagesNamed(words, wish.languages);
    final all = ref.watch(goalChooserProvider).languages;
    final count = chosen.classes.length;
    final seconds = _kept.fold(0, (n, c) => n + c.seconds);
    final level = switch (wish.level) {
      GoalLevel.beginning => GoalLevel.some,
      GoalLevel.some => GoalLevel.depth,
      GoalLevel.depth => GoalLevel.some,
    };
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Expanded(
            child: PlaylistsSurface(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      if (count > 0) ...[
                        TextField(
                          controller: _name,
                          decoration: InputDecoration(
                            labelText: words.goalName,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        Text(words.goalAiNote),
                      ],
                      if (count < _few) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            count == 0
                                ? words.goalAiNone(asked)
                                : words.goalAiFew(count, asked),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final code in all)
                              if (!wish.languages.contains(code))
                                OutlinedButton(
                                  onPressed: () => _find(
                                    languages: [
                                      for (final l in all)
                                        if (l == code ||
                                            wish.languages.contains(l))
                                          l,
                                    ],
                                  ),
                                  child: Text(
                                    words.goalAiAlso(words.languageName(code)),
                                  ),
                                ),
                            if (chosen.othersNear)
                              OutlinedButton(
                                onPressed: () => _find(level: level),
                                child: Text(
                                  wish.level == GoalLevel.depth
                                      ? words.goalAiEasier
                                      : words.goalAiHarder,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                for (final c in chosen.classes)
                  ListRow(
                    last: c == chosen.classes.last,
                    child: _ClassRow(
                      c,
                      kept: _kept.contains(c),
                      onKept: (on) =>
                          setState(() => on ? _kept.add(c) : _kept.remove(c)),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Wrap(
                    children: [
                      TextButton(
                        onPressed: ref.read(goalMakingProvider.notifier).again,
                        child: Text(words.goalAiChange),
                      ),
                      if (chosen.key != null)
                        TextButton(
                          onPressed: _report,
                          child: Text(words.goalAiReport),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (count > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: PlaylistsSurface.maxWidth - 32,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _kept.isEmpty ? null : _set,
                    icon: const Icon(Icons.flag),
                    label: Text(
                      [
                        words.setGoal,
                        if (_kept.isNotEmpty) goalLength(words, seconds),
                      ].join(' · '),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A class: the box keeps it, and the rest of the row opens it.
class _ClassRow extends StatelessWidget {
  const _ClassRow(this.chosen, {required this.kept, required this.onKept});

  final ChosenClass chosen;
  final bool kept;
  final ValueChanged<bool> onKept;

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final first = chosen.lectures.first;
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 16),
      isThreeLine: true,
      leading: Checkbox(
        value: kept,
        semanticLabel: chosen.title,
        onChanged: (on) => onKept(on!),
      ),
      title: Text(directed(chosen.title)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            joinIsolated([
              ?first.subtitle,
              if (chosen.lectures.length > 1)
                words.classCount(chosen.lectures.length),
              goalLength(words, chosen.seconds),
            ]),
          ),
          if (chosen.line.isNotEmpty) Text(directed(chosen.line)),
        ],
      ),
      onTap: () => jumpToTarget(context, UserTarget.lecture(first.id)),
    );
  }
}
