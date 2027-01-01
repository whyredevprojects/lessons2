import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// The goals in a lecture-library app, by taps.

class _Player extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async {}

  @override
  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
    bool inQueue = false,
  }) async => state = PlaybackState(currentLecture: lecture, isPlaying: true);
}

class _App {
  final user = FakeUserStateDataSource();
  final store = MemoryGoalStore();
  late final GoRouter router;
  late final ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final downloads = FakeDownloadService();
    container = ProviderContainer(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(MockContentDataSource()),
        userStateDataSourceProvider.overrideWithValue(user),
        playbackProvider.overrideWith(_Player.new),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            itemsActions: const [SetGoalAction()],
            tabs: [goalsTab()],
          ),
        ),
        ...goalsOverrides(store: store),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: interfaceDelegates,
          supportedLocales: const [Locale('en'), Locale('he')],
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> go(WidgetTester tester, String location) async {
    router.go(location);
    await settle(tester);
  }

  String get location => router.state.uri.toString();
  List<Goal> get goals => container.read(goalsProvider);
}

void main() {
  testWidgets('with no goals, the tab says how to set one', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.tap(tester, find.byKey(TestKeys.navGoals));
    expect(find.text(englishWords.noGoals), findsOneWidget);
    await app.tap(tester, find.text(englishWords.browseClasses));
    expect(app.location, '/');
  });

  testWidgets('a section is set as a goal, gone on with, and finished', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    await app.go(tester, '/nav/genesis');
    await app.tap(tester, find.text(englishWords.setAsGoal));
    await tester.enterText(find.byType(TextField), 'My Genesis');
    await app.tap(tester, find.text(englishWords.setGoal));

    final goal = app.goals.single;
    expect(goal.name, 'My Genesis');
    expect(goal.items, isNotEmpty);
    expect(find.text(englishWords.goalSet), findsOneWidget);
    // The page says so, and leads there.
    await app.tap(tester, find.text(englishWords.yourGoal));
    expect(app.location, '/goals/${goal.id}');

    await app.go(tester, '/goals');
    expect(find.text('My Genesis'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.startGoal));
    expect(
      app.container.read(playbackProvider).currentLecture?.id,
      goal.items.first.id,
    );
    expect(app.location, '/goals', reason: 'it plays from the tab');
    expect(find.text(englishWords.nowPlaying), findsOneWidget);

    for (final item in goal.items) {
      await app.user.markCompleted(item.id, durationSeconds: item.seconds);
    }
    await app.settle(tester);
    expect(
      find.textContaining('${englishWords.finishedGoals} (1)'),
      findsOneWidget,
    );
  });

  testWidgets('several items are picked with a long press, and Back stops '
      'picking', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.go(tester, '/nav/genesis');
    final first = find.byKey(TestKeys.navigationChildTile('lecture:lec1'));
    await tester.longPress(first);
    await app.settle(tester);
    expect(find.byKey(TestKeys.pickingBar), findsOneWidget);
    expect(find.text(englishWords.selectedCount(1)), findsOneWidget);

    await tester.binding.handlePopRoute();
    await app.settle(tester);
    expect(find.byKey(TestKeys.pickingBar), findsNothing);
    expect(app.location, '/nav/genesis');

    await app.tap(tester, find.byKey(TestKeys.startPicking));
    await app.tap(tester, find.byKey(TestKeys.pickable('lecture:lec1')));
    await app.tap(tester, find.text(englishWords.addToGoal));
    await app.tap(tester, find.text(englishWords.setGoal));
    expect(app.goals.single.items.single.id, 'lec1');
    expect(app.goals.single.sources, isEmpty);
    expect(find.byKey(TestKeys.pickingBar), findsNothing);
  });

  testWidgets('a class is added to a goal there is', (tester) async {
    final app = _App();
    await app.store.save(
      Goal(
        id: 'g',
        name: 'Mornings',
        kind: 'classes',
        items: const [GoalItem('lec2', seconds: 60)],
        createdAt: DateTime(2026),
        usedAt: DateTime(2026),
      ),
    );
    await app.pump(tester);
    await app.go(tester, '/lecture/lec1');
    await app.tap(tester, find.text(englishWords.addToGoal));
    await app.tap(tester, find.text('Mornings'));
    expect([for (final i in app.goals.single.items) i.id], ['lec2', 'lec1']);
  });

  testWidgets('a goal\'s page: done, undone, done up to here, removed, '
      'renamed, deleted', (tester) async {
    final app = _App();
    await app.store.save(
      Goal(
        id: 'g',
        name: 'Mornings',
        kind: 'classes',
        items: const [
          GoalItem('lec1', seconds: 60),
          GoalItem('lec2', seconds: 60),
          GoalItem('gone', seconds: 60),
        ],
        createdAt: DateTime(2026),
        usedAt: DateTime(2026),
      ),
    );
    await app.pump(tester);
    await app.go(tester, '/goals/g');
    expect(find.text(englishWords.notAvailableAnyMore), findsOneWidget);

    await app.tap(tester, find.byType(Checkbox).first);
    expect(app.user.completionItems.single.lectureId, 'lec1');
    expect(find.text('${englishWords.doneWord} (1)'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.undo));
    expect(app.user.completionItems, isEmpty);

    Future<void> menu(int row, String item) async {
      await app.tap(tester, find.byIcon(Icons.more_vert).at(row));
      await app.tap(tester, find.text(item).last);
    }

    await app.user.markCompleted('lec1', durationSeconds: 60);
    app.container.invalidate(completionsListProvider);
    await app.settle(tester);
    // The first of those left, after the goal's own menu.
    await menu(1, englishWords.doneUpToHere);
    expect(app.user.completionItems, hasLength(2));
    await app.tap(tester, find.text(englishWords.undo));
    expect(
      app.user.completionItems.single.lectureId,
      'lec1',
      reason: 'done before that',
    );
    await menu(1, englishWords.doneUpToHere);
    expect(
      {for (final c in app.user.completionItems) c.lectureId},
      {'lec1', 'lec2'},
    );
    await menu(1, englishWords.removeFromGoal);
    expect([for (final i in app.goals.single.items) i.id], ['lec1', 'lec2']);

    await menu(0, englishWords.renameGoal);
    await tester.enterText(find.byType(TextField), 'Evenings');
    await app.tap(tester, find.text(englishWords.save));
    expect(app.goals.single.name, 'Evenings');

    await menu(0, englishWords.deleteGoal);
    await app.tap(tester, find.text(englishWords.delete));
    expect(app.goals, isEmpty);
    expect(app.location, '/goals');
    expect(app.user.completionItems, hasLength(2));
  });

  testWidgets('classes of one group are one row, that opens', (tester) async {
    final app = _App();
    await app.store.save(
      Goal(
        id: 'g',
        name: 'Joy',
        kind: 'classes',
        items: const [
          GoalItem('lec3', seconds: 60),
          GoalItem('lec1', seconds: 60),
          GoalItem('lec2', seconds: 60),
        ],
        createdAt: DateTime(2026),
        usedAt: DateTime(2026),
      ).grouped(const [
        GoalGroup('One maamar', ids: ['lec1', 'lec2']),
      ]).madeByAi(),
    );
    await app.pump(tester);
    await app.go(tester, '/goals/g');
    expect(find.text(englishWords.goalAiChose), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(2));
    await app.tap(tester, find.text('One maamar'));
    expect(find.byType(Checkbox), findsNWidgets(4));

    // The whole group at once, and back.
    await app.tap(tester, find.byType(Checkbox).at(1));
    expect(
      {for (final c in app.user.completionItems) c.lectureId},
      {'lec1', 'lec2'},
    );
    expect(find.text('${englishWords.doneWord} (1)'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.undo));
    expect(app.user.completionItems, isEmpty);

    await app.tap(tester, find.byIcon(Icons.more_vert).at(2));
    await app.tap(tester, find.text(englishWords.removeFromGoal));
    expect(app.goals.single.items.single.id, 'lec3');
    expect(app.goals.single.groups, isEmpty);
  });

  testWidgets('a section added to a goal of another is a group beside it', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    await app.go(tester, '/nav/genesis');
    await app.tap(tester, find.text(englishWords.setAsGoal));
    await app.tap(tester, find.text(englishWords.setGoal));
    expect(app.goals.single.groups, isEmpty);
    final name = app.goals.single.name;
    await app.go(tester, '/nav/exodus');
    await app.tap(tester, find.text(englishWords.setAsGoal));
    await app.tap(tester, find.text(name));
    final goal = app.goals.single;
    expect([for (final g in goal.groups) g.name].first, name);
    expect({for (final g in goal.groups) g.source}, goal.sources);
  });

  testWidgets('a section is made a favorite', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.go(tester, '/nav/genesis');
    await app.tap(tester, find.byKey(TestKeys.favoriteToggle));
    final favorite = (await app.user.getFavorites()).single;
    expect(favorite.target, const UserTarget.navigationTag('genesis'));
    await app.tap(tester, find.byKey(TestKeys.favoriteToggle));
    expect(await app.user.getFavorites(), isEmpty);
  });

  testWidgets('in Hebrew', (tester) async {
    final app = _App();
    await app.pump(tester, locale: const Locale('he'));
    await app.tap(tester, find.byKey(TestKeys.navGoals));
    final words = lookupAppLocalizations(const Locale('he'));
    expect(find.text(words.noGoals), findsOneWidget);
  });
}
