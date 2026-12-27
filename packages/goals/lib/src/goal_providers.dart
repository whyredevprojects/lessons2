import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_store.dart';

final goalStoreProvider = Provider<GoalStore>((ref) => MemoryGoalStore());

/// What the app's goals can be made of ([GoalKind]), in the order they are
/// offered.
final goalKindsProvider = Provider<List<GoalKind>>((ref) => const []);

/// The goals, the last gone on with first.
final goalsProvider = NotifierProvider<GoalsNotifier, List<Goal>>(
  GoalsNotifier.new,
);

/// One goal; null once it is deleted.
final goalProvider = Provider.autoDispose.family<Goal?, String>(
  (ref, id) =>
      ref.watch(goalsProvider).where((goal) => goal.id == id).firstOrNull,
);

class GoalsNotifier extends Notifier<List<Goal>> {
  GoalStore get _store => ref.read(goalStoreProvider);

  @override
  List<Goal> build() => _sorted(ref.watch(goalStoreProvider).read());

  static List<Goal> _sorted(List<Goal> goals) =>
      goals..sort((a, b) => b.usedAt.compareTo(a.usedAt));

  /// Sets a goal of [items], each once.
  Future<Goal> add({
    required String name,
    required String kind,
    required List<GoalItem> items,
    Map<String, String> options = const {},
    Set<String> sources = const {},
  }) async {
    final now = DateTime.now();
    final goal = Goal(
      id: now.microsecondsSinceEpoch.toRadixString(36),
      name: name,
      kind: kind,
      items: const [],
      createdAt: now,
      usedAt: now,
      options: options,
    ).adding(items, sources: sources);
    await save(goal);
    return goal;
  }

  /// Saves [goal] in place of the one it was made from.
  Future<void> save(Goal goal) {
    state = _sorted([
      for (final g in state)
        if (g.id != goal.id) g,
      goal,
    ]);
    return _store.save(goal);
  }

  /// The listener goes on with [goalId] now.
  Future<void> use(String goalId) async {
    final goal = state.where((g) => g.id == goalId).firstOrNull;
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
