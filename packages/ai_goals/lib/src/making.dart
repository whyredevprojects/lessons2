import 'dart:async';

import 'package:app_core/app_core.dart' show userStateDataSourceProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart' show goalsLocation;
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';

import 'chooser.dart';

const aiGoalLocation = '$goalsLocation/new';

final goalChooserProvider = Provider<GoalChooser>(
  (ref) => throw UnimplementedError('aiGoalsOverrides'),
);

/// How it stands with the goal the listener asks AI for.
typedef GoalMaking = ({
  String topic,
  GoalLevel level,
  bool busy,
  PlaylistRefusal? refusal,

  /// What was chosen, to look over.
  ChosenGoal? chosen,
});

/// Asks for a goal. Apart from the page that shows it: the listener can leave
/// while the classes are looked for, and open one of them to see what it is.
class GoalMakingNotifier extends Notifier<GoalMaking> {
  static const _nothing = (
    topic: '',
    level: GoalLevel.some,
    busy: false,
    refusal: null,
    chosen: null,
  );

  /// The last asked: what comes of one before it, or of one the listener
  /// stopped, is nothing any more.
  int _asked = 0;

  @override
  GoalMaking build() {
    // Signed in since: what was refused before says nothing now.
    ref.listen(goalChooserProvider, (_, _) {
      if (!state.busy && state.chosen == null) again();
    });
    return _nothing;
  }

  void draft({String? topic, GoalLevel? level}) => state = (
    topic: topic ?? state.topic,
    level: level ?? state.level,
    busy: state.busy,
    refusal: state.refusal,
    chosen: state.chosen,
  );

  /// Back to what was asked, to change it. Stops what is looked for.
  void again() {
    _asked++;
    state = (
      topic: state.topic,
      level: state.level,
      busy: false,
      refusal: null,
      chosen: null,
    );
  }

  /// It is a goal now.
  void clear() {
    _asked++;
    state = _nothing;
  }

  /// False when it was stopped, or something else was asked for since.
  Future<bool> find() async {
    final asked = ++_asked;
    final wish = (
      topic: state.topic,
      level: state.level,
      languages: ref.read(playlistLanguagesProvider),
    );
    state = (
      topic: wish.topic,
      level: wish.level,
      busy: true,
      refusal: null,
      chosen: null,
    );
    PlaylistRefusal? refusal;
    ChosenGoal? chosen;
    try {
      final chooser = ref.read(goalChooserProvider);
      final done = await ref.read(userStateDataSourceProvider).getCompletions();
      chosen = await chooser.choose(
        wish,
        done: [for (final c in done) c.lectureId],
      );
    } on PlaylistRefused catch (e) {
      refusal = e.why;
    } on Object {
      refusal = PlaylistRefusal.failed;
    }
    if (!ref.mounted || asked != _asked) return false;
    state = (
      topic: wish.topic,
      level: wish.level,
      busy: false,
      refusal: refusal,
      chosen: chosen,
    );
    return true;
  }
}

final goalMakingProvider = NotifierProvider<GoalMakingNotifier, GoalMaking>(
  GoalMakingNotifier.new,
);

/// Looks for the classes, and says so to whoever went on to something else
/// meanwhile.
Future<void> findClasses(BuildContext context, WidgetRef ref) async {
  final router = GoRouter.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final words = context.l10n;
  if (!await ref.read(goalMakingProvider.notifier).find()) return;
  if (router.state.matchedLocation == aiGoalLocation) return;
  final now = container.read(goalMakingProvider);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          now.chosen?.classes.isNotEmpty ?? false
              ? words.goalAiReady(isolated(now.chosen!.wish.topic))
              : words.goalAiFailed,
        ),
        // With an action it would stay up until it is dismissed.
        persist: false,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: words.view,
          onPressed: () => router.go(aiGoalLocation),
        ),
      ),
    );
}
