import 'dart:async';
import 'dart:convert';

import 'package:ai_goals/ai_goals.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:data_mock/data_mock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:goals/goals.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';
import 'package:ui/ui.dart';

/// A goal made with AI in a lecture-library app, by taps, over a server that
/// isn't there.

final _w = englishWords;

void main() {
  late List<Map<String, Object?>> asked;
  late Map<String, Object?> reply;
  late int status;
  Completer<void>? gate;
  late ProviderContainer container;
  late GoRouter router;
  var signIns = 0;

  Map<String, Object?> item(List<String> ids, {String? name}) => {
    'ids': ids,
    if (name != null) 'name': [name, null],
    'line': ['About ${ids.first}', null],
    'seconds': 60,
  };

  setUp(() {
    asked = [];
    gate = null;
    status = 200;
    signIns = 0;
    reply = {
      'topic': 'Joy',
      'outside': 0,
      'key': 'goal:k',
      'items': [
        item(['lec3']),
        item(['lec1', 'lec2'], name: 'One maamar'),
        // Of a newer catalog, and a kind of item this version doesn't know.
        item(['unknown']),
        {'text': 'tanya:26'},
      ],
    };
  });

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

  Future<void> open(WidgetTester tester, {bool signedIn = true}) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = MockContentDataSource();
    final lectures = {
      for (final id in ['lec1', 'lec2', 'lec3'])
        id: await content.getLecture(id),
    };
    final user = FakeUserStateDataSource();
    await user.markCompleted('heard', durationSeconds: 1);
    final client = MockClient((r) async {
      asked.add(jsonDecode(r.body) as Map<String, Object?>);
      await gate?.future;
      return http.Response.bytes(utf8.encode(jsonEncode(reply)), status);
    });
    container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(content),
        userStateDataSourceProvider.overrideWithValue(user),
        audioPlayerPortProvider.overrideWithValue(FakeAudioPlayerPort()),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        ...playlistOverrides(
          store: MemoryPlaylistStore(),
          source: (_) => PlaylistServer(
            Uri.parse('https://s'),
            token: null,
            languages: const ['en', 'he'],
            lecture: (id) => lectures[id],
            titled: (en, he) => en ?? he ?? '',
            page: (id, at) => Uri.parse('https://x'),
            openSignIn: (_) {},
          ),
          classesUnder: (_) =>
              (page) async => const [],
        ),
        ...aiGoalsOverrides(
          (_) => GoalServer(
            Uri.parse('https://s'),
            token: signedIn ? 't' : null,
            languages: const ['en', 'he'],
            lecture: (id) => lectures[id],
            titled: (en, he) => en ?? he ?? '',
            openSignIn: (_) => signIns++,
            client: client,
          ),
        ),
        ...goalsOverrides(store: MemoryGoalStore(), maker: aiGoalMaker),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            tabs: [goalsTab(routes: aiGoalRoutes())],
            contact: 'us@example.org',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(appRouterProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: interfaceDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await settle(tester);
    await tap(tester, find.byKey(TestKeys.navGoals));
    await tap(tester, find.text(_w.goalWithAi));
  }

  Future<void> find_(WidgetTester tester, [String topic = 'joy']) async {
    await tester.enterText(find.byType(TextField), topic);
    await tap(tester, find.text(_w.goalAiFind));
  }

  List<Goal> goals() => container.read(goalsProvider);

  testWidgets('a topic, a level and languages; what is kept is a goal', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text(_w.goalAiDepth));
    await tap(tester, find.text(_w.languageName('he')));
    await find_(tester);
    expect(asked.single, {
      'topic': 'joy',
      'level': 3,
      'langs': ['en'],
      'done': ['heard'],
    });
    expect(find.text('About lec3'), findsOneWidget);
    expect(find.text('One maamar'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(2));
    expect(goals(), isEmpty, reason: 'only once it was looked over');

    await tap(tester, find.textContaining(_w.setGoal));
    final goal = goals().single;
    expect(goal.name, 'Joy');
    expect(goal.byAi, isTrue);
    expect([for (final i in goal.items) i.id], ['lec3', 'lec1', 'lec2']);
    expect(goal.groups.single.name, 'One maamar');
    expect(router.state.uri.toString(), '/goals/${goal.id}');

    // And the page is ready for another.
    router.go('/goals/new');
    await settle(tester);
    expect(find.text(_w.goalAiFind), findsOneWidget);
  });

  testWidgets('a class that was unticked stays out', (tester) async {
    await open(tester);
    await find_(tester);
    await tap(tester, find.byType(Checkbox).last);
    await tester.enterText(find.byType(TextField), 'Mine');
    await tap(tester, find.textContaining(_w.setGoal));
    expect([for (final i in goals().single.items) i.id], ['lec3']);
    expect(goals().single.groups, isEmpty);
    expect(goals().single.name, 'Mine');
  });

  testWidgets('opening a class loses nothing', (tester) async {
    await open(tester);
    await find_(tester);
    await tap(tester, find.text('About lec3'));
    expect(router.state.uri.path, contains('lec3'));
    await tap(tester, find.byKey(TestKeys.navGoals));
    expect(find.text('One maamar'), findsOneWidget);
  });

  testWidgets('with few, it says so and offers to look further', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text(_w.languageName('he')));
    reply = {
      'topic': 'Joy',
      'outside': 2,
      'items': [
        item(['lec3']),
      ],
    };
    await find_(tester);
    expect(find.text(_w.goalAiFew(1, 'English')), findsOneWidget);
    await tap(tester, find.text(_w.goalAiHarder));
    expect(asked.last['level'], 3);
    await tap(tester, find.text(_w.goalAiAlso('Hebrew')));
    expect(asked.last['langs'], ['en', 'he']);
    expect(asked.last['level'], 3);

    reply = {'topic': 'Joy', 'outside': 0, 'items': <Object>[]};
    await tap(tester, find.text(_w.goalAiChange));
    await find_(tester);
    expect(find.textContaining('No classes were found'), findsOneWidget);
    expect(find.textContaining(_w.setGoal), findsNothing);
  });

  testWidgets('stopped while it looks, and told when it is done elsewhere', (
    tester,
  ) async {
    await open(tester);
    gate = Completer();
    await find_(tester);
    expect(find.text(_w.goalAiWaiting), findsOneWidget);
    await tap(tester, find.text(_w.cancel));
    gate!.complete();
    await settle(tester);
    expect(find.text('One maamar'), findsNothing);
    expect(find.text('joy'), findsOneWidget, reason: 'what was typed stays');

    gate = Completer();
    await find_(tester);
    router.go('/');
    await settle(tester);
    gate!.complete();
    await settle(tester);
    await tap(tester, find.text(_w.view));
    expect(find.text('One maamar'), findsOneWidget);
  });

  testWidgets('signed out, it asks to sign in and keeps what was typed', (
    tester,
  ) async {
    await open(tester, signedIn: false);
    await tester.enterText(find.byType(TextField), 'joy');
    await tap(tester, find.text(_w.goalAiSignIn));
    expect(signIns, 1);
    expect(asked, isEmpty);
    expect(find.text('joy'), findsOneWidget);
  });

  testWidgets('a refusal is said, and the classes can be reported', (
    tester,
  ) async {
    await open(tester);
    status = 422;
    final good = reply;
    reply = {'error': 'topic'};
    await find_(tester);
    expect(find.text(_w.goalAiRefused), findsOneWidget);
    status = 429;
    reply = {'error': 'user_day'};
    await find_(tester);
    expect(find.textContaining('You have used your AI goals'), findsOneWidget);
    expect(find.textContaining('us@example.org'), findsOneWidget);
    reply = {'error': 'day'};
    await find_(tester);
    expect(find.textContaining('us@example.org'), findsNothing);
    status = 200;
    reply = good;
    await find_(tester);
    await tap(tester, find.text(_w.goalAiReport));
    expect(asked.last, {'report': 'goal:k', 'topic': 'Joy'});
    expect(find.text(_w.playlistReported), findsOneWidget);
  });
}
