import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_goals/src/chapter_goals.dart';
import 'package:text_goals/src/teacher_plans.dart';
import 'package:text_goals/text_goals.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';
import 'package:ui/ui.dart' show TestKeys;

ChapterClass _class(
  String id,
  String teacher, {
  String? course,
  int minutes = 60,
  bool apart = false,
}) => ChapterClass(
  id: id,
  seriesId: teacher,
  series: 'Rabbi $teacher',
  course: course,
  seconds: minutes * 60,
  apart: apart,
);

/// Four chapters. Levi has classes on the first three, twice on the first;
/// Cohen on the last.
final _classes = {
  'c1': [_class('l1', 'levi'), _class('l1b', 'levi', course: 'again')],
  'c2': [_class('l2', 'levi')],
  'c3': [_class('l2', 'levi')],
  'c4': [_class('k4', 'cohen')],
};

class _App {
  _App({this.classes});

  final Map<String, List<ChapterClass>>? classes;
  final user = FakeUserStateDataSource();
  final store = MemoryGoalStore();
  final marks = MemoryChapterMarksStore();
  late final ProviderContainer container;
  late final GoRouter router;

  Future<void> make() async {
    container = await readerTestContainer(
      text: const [
        TextNode(
          children: [TextLine(id: 'w1', text: 'שמע ישראל')],
        ),
      ],
      chapterKeys: const ['c1', 'c2', 'c3', 'c4'],
      userState: user,
      plugins: [
        TextGoalsPlugin(
          marks: marks,
          classesOfChapter: (_) =>
              (key) async => (classes ?? _classes)[key] ?? const [],
        ),
      ],
      overrides: [
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(tabs: [goalsTab()]),
        ),
        ...goalsOverrides(store: store, kinds: const [ChapterGoals()]),
      ],
    );
    addTearDown(container.dispose);
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await make();
    router = container.read(textRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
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

  String get location => router.state.uri.toString();
  List<Goal> get goals => container.read(goalsProvider);

  Future<Goal> goal(List<String> keys, {String? teacher}) => container
      .read(goalsProvider.notifier)
      .add(
        name: 'Tanya',
        kind: ChapterGoals.kindId,
        items: [for (final k in keys) GoalItem(k)],
        options: {ChapterGoals.teacher: ?teacher},
      );

  Future<GoalStatus> status(Goal goal) {
    final provider = chapterGoalStatusProvider(goal.id);
    container.listen(provider, (_, _) {});
    return container.read(provider.future);
  }
}

void main() {
  group('teachers', () {
    test('who is on the most chapters is first, after one apart', () {
      final plans = teacherPlans({
        ..._classes,
        'c5': [_class('r', 'rebbe', apart: true)],
      });
      expect([for (final p in plans) p.choice], ['rebbe', 'levi', 'cohen']);
      expect(plans[1].classes.keys, ['c1', 'c2', 'c3']);
    });

    test('of one who taught it more than once, the course that reaches the '
        'most', () {
      final plan = teacherPlans(_classes).first;
      expect([for (final c in plan.classes['c1']!) c.id], ['l1']);
    });
  });

  group('how far a goal is', () {
    test('chapters are done when marked, and time left is the teacher\'s '
        'classes, each once', () async {
      final app = _App();
      await app.make();
      final goal = await app.goal(['c1', 'c2', 'c3', 'c4'], teacher: 'levi');
      final before = await app.status(goal);
      expect((before.done, before.next?.id), (0, 'c1'));
      expect(before.left, 'About 2 h of classes left, on 3 of 4 chapters');

      await app.container.read(chapterMarksProvider.notifier).mark([
        'c2',
      ], DateTime.now());
      final after = await app.status(goal);
      expect((after.done, after.next?.id), (1, 'c3'));
      expect(after.lately, '1 chapter in the last 7 days');
    });

    test('without a teacher, no time is guessed', () async {
      final app = _App();
      await app.make();
      expect((await app.status(await app.goal(['c1']))).left, isNull);
    });
  });

  testWidgets('the whole text is set as a goal with a teacher, read and '
      'finished', (tester) async {
    final app = _App();
    await app.pump(tester);
    await app.tap(tester, find.text(englishWords.setAsGoal));
    expect(find.text('4 chapters'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.noPreference));
    expect(find.text('On 3 of 4 chapters'), findsOneWidget);
    await app.tap(tester, find.text('Rabbi levi').last);
    await app.tap(tester, find.text(englishWords.setGoal));
    expect(app.goals.single.options, {ChapterGoals.teacher: 'levi'});
    expect(find.text(englishWords.yourGoal), findsOneWidget);

    await app.tap(tester, find.byKey(TestKeys.navGoals));
    await app.tap(tester, find.text(englishWords.startGoal));
    expect(app.location, '/text/c1');
    expect(app.container.read(textSettingsProvider).preferredSeriesId, 'levi');
    expect(app.container.read(playbackProvider).currentLecture, isNull);

    await app.tap(tester, find.text(englishWords.markChapterDone));
    expect(app.marks.read().keys, ['c1']);
    expect(find.textContaining('1 of 4 chapters in'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.undo));
    expect(app.marks.read(), isEmpty);

    for (var i = 1; i <= 4; i++) {
      expect(app.location, '/text/c$i');
      await app.tap(tester, find.text(englishWords.markChapterDone));
      if (i < 4) await app.tap(tester, find.textContaining('Next: '));
    }
    expect(find.textContaining('You finished'), findsOneWidget);
    await app.tap(tester, find.text(englishWords.seeGoal));
    expect(app.location, '/goals/${app.goals.single.id}');
  });

  test('a goal of a part gets the chapters it gets; one of chapters picked '
      'does not', () async {
    final app = _App();
    await app.make();
    final notifier = app.container.read(goalsProvider.notifier);
    final part = await notifier.add(
      name: 'Tanya',
      kind: ChapterGoals.kindId,
      items: const [
        GoalItem('c1', followed: true),
        GoalItem('c3', followed: true),
      ],
      sources: {ChapterGoals.sourceOf('book')},
    );
    final picked = await app.goal(['c1', 'c3']);
    app.container.listen(goalsProvider, (_, _) {});
    await pumpEventQueue();
    List<String> keys(Goal goal) => [
      for (final i in app.goals.firstWhere((g) => g.id == goal.id).items) i.id,
    ];
    expect(keys(part), ['c1', 'c2', 'c3', 'c4']);
    expect(keys(picked), ['c1', 'c3']);
  });

  testWidgets('Listen plays the teacher\'s next class and opens the chapter', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    await app.goal(['c1', 'c2'], teacher: 'levi');
    app.user.savePosition('l1', const Duration(minutes: 3));
    await app.tap(tester, find.byKey(TestKeys.navGoals));
    await app.tap(tester, find.text(englishWords.listen));
    final playback = app.container.read(playbackProvider);
    expect(playback.currentLecture?.id, 'l1');
    expect(playback.position, const Duration(minutes: 3));
    expect(app.location, '/text/c1');
  });

  testWidgets('chapters are picked from the contents', (tester) async {
    final app = _App(classes: const {});
    await app.pump(tester);
    await app.tap(tester, find.byKey(TestKeys.startPicking));
    await app.tap(tester, find.byKey(TestKeys.pickable('c3')));
    await app.tap(tester, find.byKey(TestKeys.pickable('c2')));
    await app.tap(tester, find.text(englishWords.addToGoal));
    expect(find.text(englishWords.noPreference), findsNothing);
    await app.tap(tester, find.text(englishWords.setGoal));
    expect([for (final i in app.goals.single.items) i.id], ['c2', 'c3']);
  });

  testWidgets('a chapter in no goal can be set as one from its end', (
    tester,
  ) async {
    final app = _App();
    await app.pump(tester);
    app.router.go('/text/c2');
    await app.settle(tester);
    await app.tap(tester, find.text(englishWords.setAsGoal));
    await app.tap(tester, find.text(englishWords.setGoal));
    expect(app.goals.single.items.single.id, 'c2');
    expect(find.text(englishWords.markChapterDone), findsOneWidget);
  });
}
