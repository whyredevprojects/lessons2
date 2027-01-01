import 'dart:async';

import 'package:flutter/widgets.dart' show BuildContext, IconData, Widget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart' show AppLocalizations;

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_store.dart';
import 'mixed_goals.dart';

final goalStoreProvider = Provider<GoalStore>((ref) => MemoryGoalStore());

/// What the app's goals can be made of ([GoalKind]), in the order they are
/// offered.
final goalKindsProvider = Provider<List<GoalKind>>((ref) => const []);

/// What an app says on the tab under the goals ([hasGoals]), or under the way
/// to set the first.
typedef GoalsNote = Widget Function(
  BuildContext context, {
  required bool hasGoals,
});

final goalsNoteProvider = Provider<GoalsNote?>((ref) => null);

/// A way to set a goal other than from a page of the library: a button on the
/// tab that leads to a page of its own ([goalsTab]'s `routes`).
typedef GoalMaker = ({
  String Function(AppLocalizations words) label,
  IconData icon,
  String location,
});

final goalMakerProvider = Provider<GoalMaker?>((ref) => null);

/// The goals, the last gone on with first.
final goalsProvider = NotifierProvider<GoalsNotifier, List<Goal>>(
  GoalsNotifier.new,
);

/// One goal, or a kind's part of a mixed one ([Goal.of]); null once it is
/// deleted.
final goalProvider = Provider.autoDispose.family<Goal?, String>((ref, id) {
  final whole = Goal.wholeId(id);
  final goal = ref
      .watch(goalsProvider)
      .where((goal) => goal.id == whole)
      .firstOrNull;
  return id == whole ? goal : goal?.of(id.substring(whole.length + 1));
});

class GoalsNotifier extends Notifier<List<Goal>> {
  GoalStore get _store => ref.read(goalStoreProvider);

  /// What the pages that goals were set from have now, by kind and source.
  final _pages =
      <(String, String), ProviderSubscription<AsyncValue<List<GoalItem>>>>{};

  @override
  List<Goal> build() {
    _pages.clear();
    ref.watch(goalKindsProvider);
    return _sorted([
      for (final goal in ref.watch(goalStoreProvider).read()) _followed(goal),
    ]);
  }

  /// [goal] with what its pages have by now; heard of again when that
  /// changes.
  Goal _followed(Goal goal) {
    final kind = kindOfId(ref.read(goalKindsProvider), goal.kind);
    if (kind == null) return goal;
    final found = <String, List<GoalItem>>{};
    for (final source in goal.sources) {
      final page = _pages[(kind.id, source)] ??= ref.listen(
        kind.itemsOf(source),
        (_, _) => _catchUp(),
      );
      // Not what it had before, while it is read again.
      final now = page.read();
      if (now case AsyncData(:final value) when !now.isLoading) {
        found[source] = value;
      }
    }
    final next = goal.following(found);
    if (!identical(next, goal)) unawaited(_store.save(next));
    return next;
  }

  void _catchUp() {
    final next = [for (final goal in state) _followed(goal)];
    for (final (i, goal) in next.indexed) {
      if (!identical(goal, state[i])) {
        state = next;
        return;
      }
    }
  }

  static List<Goal> _sorted(List<Goal> goals) =>
      goals..sort((a, b) => b.usedAt.compareTo(a.usedAt));

  /// Sets a goal of [items], each once.
  Future<Goal> add({
    required String name,
    required String kind,
    required List<GoalItem> items,
    Map<String, String> options = const {},
    Set<String> sources = const {},
    List<GoalGroup> groups = const [],
    bool byAi = false,
  }) async {
    final now = DateTime.now();
    final bare = Goal(
      id: now.microsecondsSinceEpoch.toRadixString(36),
      name: name,
      kind: kind,
      items: const [],
      createdAt: now,
      usedAt: now,
      options: options,
    ).adding(items, sources: sources).grouped(groups);
    final goal = byAi ? bare.madeByAi() : bare;
    await save(goal);
    return goal;
  }

  /// Saves [goal] in place of the one it was made from.
  Future<void> save(Goal goal) async {
    state = _sorted([
      for (final g in state)
        if (g.id != goal.id) g,
      goal,
    ]);
    await _store.save(goal);
    if (ref.mounted) _catchUp();
  }

  /// The listener goes on with [goalId] now.
  Future<void> use(String goalId) async {
    final goal = state.where((g) => g.id == Goal.wholeId(goalId)).firstOrNull;
    if (goal != null) await save(goal.copyWith(usedAt: DateTime.now()));
  }

  Future<void> remove(String goalId) {
    state = [
      for (final g in state)
        if (g.id != goalId) g,
    ];
    return _store.delete(goalId);
  }
}

/// The goal whose classes play one after another; null for none.
final playingGoalProvider = NotifierProvider<PlayingGoal, String?>(
  PlayingGoal.new,
);

class PlayingGoal extends Notifier<String?> {
  @override
  String? build() => ref.watch(goalStoreProvider).playing;

  Future<void> set(String? goalId) {
    state = goalId;
    return ref.read(goalStoreProvider).setPlaying(goalId);
  }
}
