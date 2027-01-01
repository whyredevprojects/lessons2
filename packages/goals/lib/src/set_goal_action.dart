import 'package:app_core/app_core.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'class_goals.dart';
import 'goal.dart';
import 'goal_providers.dart';
import 'goal_routes.dart';
import 'goal_sheet.dart';

/// "Set as goal", for `LibraryConfig.itemsActions`: a section, a series, a
/// class, or several of them picked from a page.
class SetGoalAction extends ItemsAction {
  const SetGoalAction();

  @override
  IconData get icon => Icons.flag_outlined;

  @override
  String label(AppLocalizations words, {bool ofPage = false, bool on = false}) {
    if (on) return words.yourGoal;
    return ofPage ? words.setAsGoal : words.addToGoal;
  }

  static Goal? _goalOf(List<Goal> goals, UserTarget target) => goals
      .where(
        (goal) => switch (goal.of(ClassGoals.kindId)) {
          null => false,
          final classes => switch (target) {
            LectureUserTarget(:final id) => classes.has(id),
            _ => classes.sources.contains(target.key),
          },
        },
      )
      .firstOrNull;

  @override
  bool isOn(WidgetRef ref, UserTarget target) =>
      ref.watch(goalsProvider.select((g) => _goalOf(g, target) != null));

  @override
  Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    List<UserTarget> targets, {
    required UserTarget page,
  }) async {
    if (targets case [final target] when target == page) {
      if (_goalOf(ref.read(goalsProvider), target) case final goal?) {
        context.go(goalLocation(goal.id));
        return true;
      }
    }
    final kind = ref
        .read(goalKindsProvider)
        .where((k) => k.id == ClassGoals.kindId)
        .firstOrNull;
    if (kind == null) return false;
    return showGoalSheet(
      context,
      kind: kind,
      draft: _draft(
        // The page's ref may be gone before the classes are found.
        ProviderScope.containerOf(context, listen: false),
        targets,
        page,
      ),
      sources: {
        for (final t in targets)
          if (t is! LectureUserTarget) t.key,
      },
    );
  }

  static Future<GoalDraft> _draft(
    ProviderContainer ref,
    List<UserTarget> targets,
    UserTarget page,
  ) async {
    final under = ref.read(classesUnderProvider);
    // A goal of one thing is called after it, and of several after the page
    // they were picked from.
    final (crumbs, parts, names) = await (
      ref.read(
        breadcrumbsProvider(targets.length == 1 ? targets.single : page).future,
      ),
      Future.wait([for (final t in targets) under(t)]),
      Future.wait([
        for (final t in targets)
          if (t is! LectureUserTarget)
            ref
                .read(breadcrumbsProvider(t).future)
                .then((c) => GoalGroup(c.last.target.title, source: t.key)),
      ]),
    ).wait;
    final items = <String, GoalItem>{};
    for (final (i, part) in parts.indexed) {
      final followed = targets[i] is! LectureUserTarget;
      for (final item in part) {
        // A class picked itself, and in a section picked too, stays its own.
        if (followed && items.containsKey(item.id)) continue;
        items[item.id] = GoalItem(
          item.id,
          seconds: item.seconds,
          followed: followed,
        );
      }
    }
    return (
      name: goalName([for (final c in crumbs) c.target.title]),
      items: [...items.values],
      groups: names,
    );
  }
}

/// A goal's first name, from the way to what it is of: without the top of
/// the catalog, and of a long way its start and its end.
String goalName(List<String> path) {
  final way = path.length > 1 ? path.sublist(1) : path;
  return [
    if (way.length > 3) way.first,
    ...way.skip(way.length > 3 ? way.length - 2 : 0),
  ].join(' · ');
}
