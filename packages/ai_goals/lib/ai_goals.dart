/// "Make a goal with AI": the listener names a topic, AI on a server chooses
/// complete classes on it, and what the listener keeps of them is a goal like
/// any other.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'src/ai_goal_page.dart';
import 'src/chooser.dart';
import 'src/making.dart';

export 'src/chooser.dart';
export 'src/goal_server.dart';

/// For the `maker` of `goalsOverrides`.
final GoalMaker aiGoalMaker = (
  label: (words) => words.goalWithAi,
  icon: Icons.auto_awesome_outlined,
  location: aiGoalLocation,
);

/// For the `routes` of `goalsTab`.
List<RouteBase> aiGoalRoutes() => [
  GoRoute(path: 'new', builder: (context, state) => const AiGoalPage()),
];

/// What an app with them puts in its `ProviderScope`, beside [aiGoalMaker] and
/// [aiGoalRoutes]; it has `playlistOverrides` too.
List<Override> aiGoalsOverrides(GoalChooser Function(Ref ref) chooser) => [
  goalChooserProvider.overrideWith(chooser),
];
