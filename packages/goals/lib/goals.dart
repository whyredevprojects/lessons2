/// Goals: what a listener sets out to learn, how far they are, and a way to
/// go on.
///
/// An app adds [goalsOverrides] to its `ProviderScope`, and [goalsTab] and a
/// [SetGoalAction] to its `LibraryConfig`. Goals of something else than
/// classes are another [GoalKind], from a package of its own.
library;

import 'package:app_core/app_core.dart' show lectureQueueProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:flutter_riverpod/misc.dart' show Override;

import 'src/class_goals.dart';
import 'src/goal_kind.dart';
import 'src/goal_providers.dart';
import 'src/goal_store.dart';

export 'src/class_goals.dart'
    show ClassGoals, ClassesUnder, classesUnderProvider;
export 'src/goal.dart';
export 'src/goal_kind.dart';
export 'src/goal_providers.dart'
    show
        GoalMaker,
        GoalsNote,
        GoalsNotifier,
        goalProvider,
        goalsProvider,
        playingGoalProvider;
export 'src/goal_routes.dart' show goalLocation, goalsLocation, goalsTab;
export 'src/goal_widgets.dart' show kindOf, openGoalItem;
export 'src/goal_sheet.dart' show GoalDraft, showGoalSheet;
export 'src/goal_store.dart';
export 'src/set_goal_action.dart' show SetGoalAction, goalName;

/// [store] keeps the goals, and [kinds] is what they can be made of.
/// [classesUnder] answers for a page's classes in place of a walk through
/// the catalog. [note] is shown on the tab, under the goals, and [maker] is
/// another way to set one.
List<Override> goalsOverrides({
  required GoalStore store,
  List<GoalKind> kinds = const [ClassGoals()],
  ClassesUnder Function(Ref ref)? classesUnder,
  GoalsNote? note,
  GoalMaker? maker,
}) => [
  goalStoreProvider.overrideWithValue(store),
  goalKindsProvider.overrideWithValue(List.unmodifiable(kinds)),
  lectureQueueProvider.overrideWith(GoalQueue.new),
  if (maker != null) goalMakerProvider.overrideWithValue(maker),
  if (note != null) goalsNoteProvider.overrideWithValue(note),
  if (classesUnder != null) classesUnderProvider.overrideWith(classesUnder),
];
