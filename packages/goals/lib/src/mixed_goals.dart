import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'goal.dart';
import 'goal_kind.dart';
import 'goal_providers.dart';

/// The kind whose id is [id] of an app with [kinds]; null for none.
GoalKind? kindOfId(List<GoalKind> kinds, String id) => id == Goal.mixedKind
    ? MixedGoals(kinds)
    : kinds.where((k) => k.id == id).firstOrNull;

/// Goals of several kinds' items together: a chapter to learn, then classes.
/// Each item is its own kind's ([Goal.of]); this only puts them in one order.
class MixedGoals extends GoalKind {
  const MixedGoals(this.kinds);

  final List<GoalKind> kinds;

  @override
  String get id => Goal.mixedKind;

  /// Null for a kind this app doesn't have.
  GoalKind? _kindOf(String itemId) =>
      kinds.where((k) => k.id == Goal.kindOfItem(itemId)).firstOrNull;

  @override
  IconData get icon => Icons.flag_outlined;

  @override
  IconData get openIcon => Icons.play_arrow;

  @override
  IconData openIconOf(String itemId) =>
      _kindOf(itemId)?.openIconOf(Goal.bareId(itemId)) ?? openIcon;

  @override
  int get big => 200;

  @override
  String count(AppLocalizations words, int items) => words.goalItems(items);

  @override
  String progress(AppLocalizations words, int done, int total) =>
      words.goalItemsDone(done, total);

  @override
  String doneAlready(AppLocalizations words, int done) => '';

  /// It is set from what its parts are of.
  @override
  String browse(AppLocalizations words) => '';
  @override
  String get browseLocation => '/';

  @override
  ProviderListenable<AsyncValue<GoalStatus>> status(String goalId) =>
      _mixedStatus(goalId);

  @override
  ProviderListenable<AsyncValue<List<GoalItem>>> itemsOf(String source) =>
      _mixedItems(source);

  /// [ids], by kind, as the kind itself calls them.
  Map<GoalKind, List<String>> _byKind(Iterable<String> ids) {
    final all = <GoalKind, List<String>>{};
    for (final id in ids) {
      if (_kindOf(id) case final kind?) {
        (all[kind] ??= []).add(Goal.bareId(id));
      }
    }
    return all;
  }

  @override
  Future<Set<String>> doneOf(Read read, Iterable<String> ids) async => {
    for (final MapEntry(key: kind, value: mine) in _byKind(ids).entries)
      for (final id in await kind.doneOf(read, mine)) Goal.idIn(kind.id, id),
  };

  @override
  Future<void> setDone(
    Read read,
    List<GoalItem> items, {
    required bool done,
    bool longAgo = false,
  }) async {
    for (final kind in kinds) {
      final mine = [
        for (final i in items)
          if (Goal.kindOfItem(i.id) == kind.id)
            GoalItem(Goal.bareId(i.id), seconds: i.seconds),
      ];
      if (mine.isEmpty) continue;
      await kind.setDone(read, mine, done: done, longAgo: longAgo);
    }
  }

  @override
  Future<bool> open(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
    String itemId,
  ) async {
    final kind = _kindOf(itemId);
    final part = kind == null ? null : goal.of(kind.id);
    if (kind == null || part == null) return false;
    return kind.open(context, ref, part, Goal.bareId(itemId));
  }

  @override
  bool isCurrent(WidgetRef ref, String itemId) =>
      _kindOf(itemId)?.isCurrent(ref, Goal.bareId(itemId)) ?? false;

  @override
  ProviderListenable<AsyncValue<ItemWords>> words(GoalItem item) =>
      _kindOf(item.id)?.words(GoalItem(Goal.bareId(item.id))) ?? _unknown;

  @override
  Widget? settings(
    List<String> itemIds,
    Map<String, String> options,
    ValueChanged<Map<String, String>> onChanged,
  ) {
    for (final MapEntry(key: kind, value: mine) in _byKind(itemIds).entries) {
      if (kind.settings(mine, options, onChanged) case final found?) {
        return found;
      }
    }
    return null;
  }

  @override
  Widget? secondAction(Goal goal, GoalStatus status) {
    final next = status.next;
    final kind = next == null ? null : _kindOf(next.id);
    final part = kind == null ? null : goal.of(kind.id);
    if (next == null || kind == null || part == null) return null;
    return kind.secondAction(
      part,
      GoalStatus(
        total: part.items.length,
        doneAt: const {},
        next: GoalNext(
          Goal.bareId(next.id),
          next.title,
          hint: next.hint,
          started: next.started,
        ),
      ),
    );
  }
}

/// Of a kind this version of the app doesn't have.
final _unknown = Provider<AsyncValue<ItemWords>>(
  (ref) => AsyncError(StateError('unknown kind'), StackTrace.empty),
);

final _mixedItems = Provider.autoDispose
    .family<AsyncValue<List<GoalItem>>, String>((ref, source) {
      final id = Goal.kindOfItem(source);
      final kind = ref
          .watch(goalKindsProvider)
          .where((k) => k.id == id)
          .firstOrNull;
      if (kind == null) return const AsyncLoading();
      return ref
          .watch(kind.itemsOf(Goal.bareId(source)))
          .whenData(
            (items) => [
              for (final i in items)
                GoalItem(
                  Goal.idIn(id, i.id),
                  seconds: i.seconds,
                  followed: i.followed,
                ),
            ],
          );
    });

final _mixedStatus = Provider.autoDispose
    .family<AsyncValue<GoalStatus>, String>((ref, goalId) {
      final goal = ref.watch(goalProvider(goalId));
      if (goal == null) {
        return const AsyncData(GoalStatus(total: 0, doneAt: {}));
      }
      final kinds = MixedGoals(ref.watch(goalKindsProvider));
      final doneAt = <String, DateTime>{};
      final started = <GoalNext>[];
      final lefts = <String?>[];
      final lately = <String>[];
      for (final kind in kinds.kinds) {
        final part = goal.of(kind.id);
        if (part == null || part.items.isEmpty) continue;
        final asked = ref.watch(kind.status(part.id));
        final status = asked.value;
        if (status == null) {
          return asked.hasError
              ? AsyncError(asked.error!, asked.stackTrace!)
              : const AsyncLoading();
        }
        for (final MapEntry(:key, :value) in status.doneAt.entries) {
          doneAt[Goal.idIn(kind.id, key)] = value;
        }
        if (!status.finished) lefts.add(status.left);
        if (status.lately case final said?) lately.add(said);
        if (status.next case final next? when next.started) {
          started.add(
            GoalNext(
              Goal.idIn(kind.id, next.id),
              next.title,
              hint: next.hint,
              started: true,
            ),
          );
        }
      }

      // One left in the middle comes first, as in a goal of its kind; then
      // what is next in the goal's own order.
      GoalNext? next = started.firstOrNull;
      final skipped = {...doneAt};
      while (next == null) {
        final item = goal.nextAfterLast(skipped);
        if (item == null) break;
        final words = ref.watch(kinds.words(item));
        if (words.value case final said?) {
          next = GoalNext(item.id, said.title, hint: said.subtitle);
        } else if (words.hasError) {
          // Gone from its catalog or text.
          skipped[item.id] = GoalStatus.longAgo;
        } else {
          return const AsyncLoading();
        }
      }
      return AsyncData(
        GoalStatus(
          total: goal.items.length,
          doneAt: doneAt,
          next: next,
          // Only when it is known of all that is left.
          left: lefts.length == 1 ? lefts.single : null,
          lately: lately.isEmpty ? null : lately.join(' · '),
        ),
      );
    });
