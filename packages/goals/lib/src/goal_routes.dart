import 'package:app_shell/lecture_library.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show TestKeys;

import 'goal_page.dart';
import 'goals_page.dart';

const goalsLocation = '/goals';

String goalLocation(String goalId) =>
    '$goalsLocation/${Uri.encodeComponent(goalId)}';

/// The Goals tab, for `LibraryConfig.tabs`.
LibraryTab goalsTab() => LibraryTab(
  // The tab it took the place of. Saved on listeners' devices as their
  // start screen, which this keeps for them.
  name: 'progress',
  label: (w) => w.goals,
  icon: Icons.flag_outlined,
  selectedIcon: Icons.flag,
  key: TestKeys.navGoals,
  route: GoRoute(
    path: goalsLocation,
    builder: (context, state) => const GoalsPage(),
    routes: [
      GoRoute(
        path: ':goalId',
        builder: (context, state) =>
            GoalPage(goalId: state.pathParameters['goalId']!),
      ),
    ],
  ),
);
