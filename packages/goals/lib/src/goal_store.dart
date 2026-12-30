import 'package:app_services/app_services.dart' show openWholeBox;
import 'package:hive_ce/hive_ce.dart';

import 'goal.dart';

/// Where goals persist.
abstract interface class GoalStore {
  List<Goal> read();
  Future<void> save(Goal goal);
  Future<void> delete(String goalId);

  /// The goal the listener last played a class from.
  String? get playing;
  Future<void> setPlaying(String? goalId);
}

/// In memory: tests, and the default before an app overrides it.
class MemoryGoalStore implements GoalStore {
  final _goals = <String, Goal>{};

  @override
  String? playing;

  @override
  List<Goal> read() => [..._goals.values];

  @override
  Future<void> save(Goal goal) async => _goals[goal.id] = goal;

  @override
  Future<void> delete(String goalId) async => _goals.remove(goalId);

  @override
  Future<void> setPlaying(String? goalId) async => playing = goalId;
}

/// In a Hive box of JSON (no adapters, so no type ids to keep stable). Hive
/// must already be initialised.
class HiveGoalStore implements GoalStore {
  HiveGoalStore._(this._box, {required this.lostSome});

  static const boxName = 'goals';
  static const _goal = 'goal:';
  static const _playing = 'playing';

  final Box<String> _box;

  static Future<HiveGoalStore> open() async {
    final (:box, :lost) = await openWholeBox<String>(boxName);
    return HiveGoalStore._(box, lostSome: lost);
  }

  /// Whether some were lost as it was opened, and not deleted by anyone.
  final bool lostSome;

  /// Each change to a goal.
  Stream<void> get edits => _box.watch();

  @override
  List<Goal> read() => [
    for (final key in _box.keys)
      if (key is String && key.startsWith(_goal)) ?Goal.decode(_box.get(key)!),
  ];

  @override
  Future<void> save(Goal goal) => _box.put('$_goal${goal.id}', goal.encode());

  @override
  Future<void> delete(String goalId) => _box.delete('$_goal$goalId');

  @override
  String? get playing => _box.get(_playing);

  @override
  Future<void> setPlaying(String? goalId) =>
      goalId == null ? _box.delete(_playing) : _box.put(_playing, goalId);
}
