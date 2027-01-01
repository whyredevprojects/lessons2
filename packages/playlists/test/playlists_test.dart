import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_search/class_search.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:playlists/playlists.dart';
import 'package:playlists/src/my_playlist.dart';
import 'package:playlists/src/my_playlists.dart';
import 'package:playlists/src/playlist_player.dart';
import 'package:playlists/src/playlist_providers.dart';
import 'package:ui/ui.dart';

/// Playlists in a lecture-library app, by taps, over a server that isn't
/// there.

class _Search implements ClassSearchSource {
  @override
  String? get hint => null;
  @override
  ({int inside, int all})? get covered => null;
  @override
  List<FoundPage> pages(String text) => const [];
  @override
  FoundClasses classes(String text) => FoundClasses.none;
  @override
  Future<FoundInside> moments(String text) async => FoundInside(
    const [],
    searchedFor: text == englishWords.playlistTopicParsha ? 'Joy' : null,
  );
}

class _Answers implements ClassAnswers {
  _Answers({required this.signedIn});
  final bool signedIn;
  @override
  Future<AnswersNow?> now() async => AnswersNow(signedIn: signedIn);
  @override
  Future<List<SavedAnswer>> saved() async => const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Remembers what was asked and makes playlists of two parts each.
class _Server {
  final asked = <(String, Uri, Map<String, Object?>)>[];
  String? error;

  /// While set, making one waits for it.
  Completer<void>? gate;

  /// Playlists there still are on the topic.
  int left = 2;
  final _made = <Map<String, Object?>>[];
  List<String> _langs = const [];

  Map<String, Object?> get topic => {
    'id': 7,
    'topic': 'Joy',
    'langs': _langs,
    'more': left,
    'playlists': _made,
  };

  void make() {
    left--;
    final n = _made.length + 1;
    _made.insert(0, {
      'id': 10 + n,
      'n': n,
      'at': 0,
      'langs': _langs,
      'link': null,
      'parts': [
        for (final (id, i) in [('lec1', n), ('lec2', n)])
          {
            'id': id,
            'i': i,
            's': 10,
            'e': 30,
            'title': ['$id part $n', null],
            'lang': 'en',
          },
      ],
    });
  }

  Future<http.Response> call(http.Request r) async {
    final body = r.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(r.body) as Map<String, Object?>;
    asked.add((r.method, r.url, body));
    http.Response say(Object o, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(o)), status);
    if (r.url.path.endsWith('/shared')) return say({'link': 'https://x/p/abc'});
    if (r.method == 'GET') {
      return say({
        'topics': [if (_made.isNotEmpty) topic],
      });
    }
    if (r.method == 'DELETE') return say({'ok': true});
    await gate?.future;
    if (error case final e?) return say({'error': e}, 422);
    _langs = (body['langs']! as List).cast();
    if (left == 0) {
      return say({'id': null, 'topic': _made.isEmpty ? null : topic});
    }
    make();
    return say({'id': _made.first['id'], 'topic': topic});
  }
}

void main() {
  late _Server server;
  late FakeAudioPlayerPort port;
  late MemoryPlaylistStore store;
  late ProviderContainer container;
  var signIns = 0;

  Future<void> open(WidgetTester tester, {bool signedIn = true}) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final content = MockContentDataSource();
    final lectures = {
      for (final id in ['lec1', 'lec2']) id: (await content.getLecture(id)),
    };
    container = ProviderContainer(
      overrides: [
        contentDataSourceProvider.overrideWithValue(content),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        audioPlayerPortProvider.overrideWithValue(port),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        classSearchSourceProvider.overrideWithValue(_Search()),
        classAnswersProvider.overrideWithValue(_Answers(signedIn: signedIn)),
        ...playlistOverrides(
          store: store,
          source: (_) => PlaylistServer(
            Uri.parse('https://s'),
            token: signedIn ? 't' : null,
            languages: const ['en', 'he'],
            lecture: (id) => lectures[id],
            titled: (en, he) => en ?? he ?? '',
            page: (id, at) => Uri.parse('https://x/r/$id?t=${at.inSeconds}'),
            openSignIn: (_) => signIns++,
            client: MockClient(server.call),
          ),
          classesUnder: (_) =>
              (page) async => [
                for (final l in lectures.values)
                  if (page == UserTarget.lecture(l.id) ||
                      page is! LectureUserTarget)
                    (id: l.id, seconds: l.durationSeconds.round()),
              ],
        ),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            tabs: [classSearchTab(), playlistsTab()],
            itemsActions: const [AddToPlaylistAction()],
            underMiniPlayer: (_) => const BackToPlaylistBar(),
            contact: 'us@example.org',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            localizationsDelegates: interfaceDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: ref.watch(appRouterProvider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.navPlaylists));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.tap(what);
    await tester.pumpAndSettle();
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tap(tester, find.byKey(TestKeys.navSearch));
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Future<void> make(WidgetTester tester) async {
    await tap(tester, find.text(englishWords.playlistWithAi));
    await tester.enterText(find.byType(TextField), 'Joy');
    await tap(tester, find.text(englishWords.playlistMake));
  }

  PlaybackState playing() => container.read(playbackProvider);

  /// Hears [seconds] of the part that plays.
  Future<void> hear(WidgetTester tester, int seconds) async {
    for (var s = 0; s <= seconds; s++) {
      port.emitPosition(Duration(seconds: s));
      await tester.pump();
    }
  }

  setUp(() {
    server = _Server();
    port = FakeAudioPlayerPort();
    store = MemoryPlaylistStore();
    signIns = 0;
  });

  testWidgets('one is made on a topic, in the languages chosen, and played', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text(englishWords.playlistWithAi));
    await tap(tester, find.widgetWithText(ActionChip, 'Joy'));
    expect(server.asked.where((a) => a.$1 == 'POST'), isEmpty);
    expect(find.text('Playlist in English and Hebrew'), findsOneWidget);
    await tester.tap(find.text(englishWords.change));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Hebrew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(englishWords.close));
    await tester.pumpAndSettle();
    expect(store.languages, ['en']);
    await tester.tap(find.text(englishWords.playlistMake));
    await tester.pumpAndSettle();
    expect(server.asked.last.$3, {
      'topic': 'Joy',
      'langs': ['en'],
      'heard': <Object?>[],
    });
    expect(find.text('lec1 part 1'), findsOneWidget);
    expect(find.text(englishWords.playlistNote), findsOneWidget);
    expect(find.text(englishWords.playlistMoreFound(1)), findsOneWidget);
    await tester.tap(find.text(englishWords.play));
    await tester.pumpAndSettle();
    expect(port.setClipsCalls.single, hasLength(2));
    expect(find.textContaining('part 1 of 2'), findsOneWidget);
    // To the next one, by the mini player.
    await tester.tap(find.byKey(TestKeys.nextPart));
    await tester.pumpAndSettle();
    expect(playing().part!.index, 1);
    expect(store.places, {11: 1});
  });

  testWidgets('what was heard is marked, and is not asked for again', (
    tester,
  ) async {
    await open(tester);
    await make(tester);
    await tester.tap(find.text(englishWords.play));
    await tester.pumpAndSettle();
    port.emitPosition(const Duration(seconds: 19)); // skipped, not heard
    await tester.pump();
    expect(store.heard, isEmpty);
    await hear(tester, 13);
    expect(store.heard, ['lec1:1']);
    await tester.tap(find.text(englishWords.playlistAnother));
    await tester.pumpAndSettle();
    expect(server.asked.last.$3['heard'], ['lec1:1']);
    expect(find.text('lec1 part 2'), findsOneWidget);
    expect(find.text(englishWords.playlistNumber(1)), findsOneWidget);
  });

  testWidgets(
    'at the end the next one on the topic plays, while some are left',
    (tester) async {
      await open(tester);
      await make(tester);
      await tester.tap(find.text(englishWords.play));
      await tester.pumpAndSettle();
      port.emitClipIndex(1);
      await tester.pump();
      port.emitProcessingState(AudioProcessingState.completed);
      await tester.pumpAndSettle();
      final list = playing().part!.list as PlaylistParts;
      expect(list.playlist.number, 2);
      port.emitClipIndex(1);
      await tester.pump();
      port.emitProcessingState(AudioProcessingState.completed);
      await tester.pumpAndSettle();
      expect(playing().isPlaying, isFalse);
      expect(playing().part!.list, list);
    },
  );

  testWidgets('says when all was given, and offers the other language', (
    tester,
  ) async {
    server.left = 1;
    store.languages = ['en'];
    await open(tester);
    await make(tester);
    await tester.tap(find.text(englishWords.playlistAnother));
    await tester.pumpAndSettle();
    expect(find.text(englishWords.playlistUsedUp('English')), findsOneWidget);
    await tester.tap(find.text(englishWords.playlistAddLanguage('Hebrew')));
    await tester.pumpAndSettle();
    expect(server.asked.last.$3['langs'], ['en', 'he']);
  });

  testWidgets('goes on in a class past the part, and comes back', (
    tester,
  ) async {
    await open(tester);
    await make(tester);
    await tester.tap(find.text(englishWords.play));
    await tester.pumpAndSettle();
    await tester.tap(find.text(englishWords.playlistKeepListening));
    await tester.pumpAndSettle();
    expect(playing().part, isNull);
    expect(playing().currentLecture!.id, 'lec1');
    await tester.tap(find.byType(BackToPlaylistBar));
    await tester.pumpAndSettle();
    expect(playing().part!.index, 1);
    expect(container.read(playlistPlayerProvider), isNull);
  });

  testWidgets('is shared once confirmed, and deleted once confirmed', (
    tester,
  ) async {
    await open(tester);
    await make(tester);
    await tester.tap(find.text(englishWords.playlistShare));
    await tester.pumpAndSettle();
    expect(find.text(englishWords.playlistShareDetail), findsOneWidget);
    expect(server.asked.last.$2.path, '/v1/playlists');
    await tester.tap(find.text(englishWords.shareCreate));
    await tester.pumpAndSettle();
    expect(find.text('https://x/p/abc'), findsOneWidget);
    await tester.tap(find.text(englishWords.close));
    await tester.pumpAndSettle();
    expect(find.text(englishWords.playlistPublic), findsOneWidget);
    await tester.tap(find.byTooltip(englishWords.moreActions));
    await tester.pumpAndSettle();
    await tester.tap(find.text(englishWords.playlistDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(englishWords.delete));
    await tester.pumpAndSettle();
    expect(server.asked.last.$1, 'DELETE');
    expect(server.asked.last.$2.queryParameters, {'id': '11'});
    expect(find.text(englishWords.playlistWithAi), findsOneWidget);
    expect(container.read(playlistsProvider).value, isEmpty);
  });

  testWidgets('a search is turned into one, in the tab of its own', (
    tester,
  ) async {
    await open(tester);
    await search(tester, 'Joy');
    expect(find.text(englishWords.playlistFromSearchHow), findsOneWidget);
    await tap(tester, find.text(englishWords.playlistFromSearch));
    expect(find.text('lec1 part 1'), findsOneWidget);
    // Independent of the search, which is as it was.
    await tap(tester, find.byKey(TestKeys.navSearch));
    await tap(tester, find.text(englishWords.playlistOpen));
    expect(server.asked.where((a) => a.$1 == 'POST'), hasLength(1));
    expect(find.text('lec1 part 1'), findsOneWidget);
    await tap(tester, find.byTooltip(englishWords.playlistOpenClass).first);
    expect(find.byKey(TestKeys.page('lecture')), findsOneWidget);
  });

  testWidgets('"this week’s parsha" opens the playlist on that parsha', (
    tester,
  ) async {
    server
      .._langs = ['en']
      ..make();
    await open(tester);
    await search(tester, englishWords.playlistTopicParsha);
    await tap(tester, find.text(englishWords.playlistOpen));
    expect(find.text('lec1 part 1'), findsOneWidget);
  });

  testWidgets('it is said to be ready to who left the page meanwhile', (
    tester,
  ) async {
    await open(tester);
    server.gate = Completer();
    await tap(tester, find.text(englishWords.playlistWithAi));
    await tester.enterText(find.byType(TextField), 'Joy');
    await tester.tap(find.text(englishWords.playlistMake));
    await tester.pump();
    expect(find.text(englishWords.playlistWaiting), findsOneWidget);
    await tester.tap(find.byKey(TestKeys.navHome));
    await tester.pump(const Duration(seconds: 1));
    server.gate!.complete();
    await tester.pumpAndSettle();
    expect(
      find.text(englishWords.playlistReady(isolated('Joy'))),
      findsOneWidget,
    );
    await tap(tester, find.text(englishWords.view));
    expect(find.text('lec1 part 1'), findsOneWidget);
  });

  testWidgets('says why there is none, and asks who is signed out to sign in', (
    tester,
  ) async {
    server.error = 'topic';
    await open(tester);
    await make(tester);
    expect(find.text(englishWords.playlistRefused), findsOneWidget);
    server.error = 'help';
    await tap(tester, find.text(englishWords.playlistMake));
    expect(find.textContaining('988'), findsOneWidget);
    server
      ..error = null
      ..left = 0;
    await tap(tester, find.text(englishWords.playlistMake));
    expect(
      find.text(englishWords.playlistNone('English and Hebrew')),
      findsOneWidget,
    );
  });

  testWidgets('only who used up their own is asked if they want more', (
    tester,
  ) async {
    final asks = find.textContaining('us@example.org');
    server.error = 'day';
    await open(tester);
    await make(tester);
    expect(asks, findsNothing);
    server.error = 'user_day';
    await tap(tester, find.text(englishWords.playlistMake));
    expect(asks, findsOneWidget);
    // And on a playlist's own page, asking for another.
    server.error = null;
    await tap(tester, find.text(englishWords.playlistMake));
    server.error = 'user_month';
    await tap(tester, find.text(englishWords.playlistAnother));
    expect(asks, findsOneWidget);
  });

  testWidgets('signed out, the topic stays while signing in', (tester) async {
    await open(tester, signedIn: false);
    await search(tester, 'Joy');
    await tap(tester, find.text(englishWords.playlistFromSearch));
    expect(find.widgetWithText(TextField, 'Joy'), findsOneWidget);
    await tap(tester, find.text(englishWords.playlistSignIn));
    expect(signIns, 1);
    expect(server.asked, isEmpty);
  });

  group('one’s own', () {
    List<MyPlaylist> mine() => container.read(myPlaylistsProvider);

    Future<void> create(WidgetTester tester, String name) async {
      await tap(tester, find.text(englishWords.playlistOwn));
      await tester.enterText(find.byType(TextField), name);
      await tap(tester, find.text(englishWords.playlistCreate));
    }

    testWidgets('is named, filled from a class’s page, and played', (
      tester,
    ) async {
      await open(tester, signedIn: false);
      await create(tester, 'For the road');
      expect(find.text(englishWords.playlistOwnEmpty), findsOneWidget);
      for (final id in ['lec1', 'lec2', 'lec2']) {
        container.read(appRouterProvider).go('/lecture/$id');
        await tester.pumpAndSettle();
        await tap(tester, find.text(englishWords.playlistAddTo));
        await tap(tester, find.widgetWithText(ListTile, 'For the road'));
      }
      expect(
        find.text(englishWords.playlistAlready(isolated('For the road'))),
        findsOneWidget,
      );
      expect(mine().single.items.map((i) => i.classId), ['lec1', 'lec2']);
      await tap(tester, find.text(englishWords.view));
      await tap(tester, find.text(englishWords.play));
      expect(port.setClipsCalls.single.map((c) => c.end), [null, null]);
      await tap(tester, find.byKey(TestKeys.nextPart));
      expect(playing().currentLecture!.id, 'lec2');
      expect(mine().single.at, 'lec2');
      // Kept on the device as it is.
      expect(MyPlaylist.decode(store.mine.single)!.place, 1);
    });

    testWidgets('a whole page makes a new one, named after it', (tester) async {
      await open(tester);
      container.read(appRouterProvider).go('/series/series1');
      await tester.pumpAndSettle();
      await tap(tester, find.text(englishWords.playlistAddTo));
      await tap(tester, find.text(englishWords.playlistCreate));
      expect(mine().single.items, hasLength(2));
      expect(mine().single.name, isNotEmpty);
    });

    testWidgets('is a copy of one that AI made, and edited by itself', (
      tester,
    ) async {
      await open(tester);
      await make(tester);
      await tap(tester, find.text(englishWords.playlistSave));
      await tap(tester, find.text(englishWords.playlistIsSaved));
      expect(mine().single.name, 'Joy');
      expect(find.text(englishWords.playlistAnother), findsNothing);
      expect(find.text(englishWords.playlistNote), findsOneWidget);
      await tap(tester, find.byTooltip(englishWords.moreActions));
      await tap(tester, find.text(englishWords.playlistEdit));
      await tap(tester, find.byTooltip(englishWords.remove).first);
      expect(mine().single.items.map((i) => i.title), ['lec2 part 1']);
      await tap(tester, find.text(englishWords.undo));
      expect(mine().single.items, hasLength(2));
      await tester.timedDrag(
        find.byIcon(Icons.drag_handle).first,
        const Offset(0, 100),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(mine().single.items.first.title, 'lec2 part 1');
      await tap(tester, find.text(englishWords.playlistEditDone));
      await tap(tester, find.text(englishWords.play));
      expect(port.setClipsCalls.single.first.end, const Duration(seconds: 30));
      await tap(tester, find.byTooltip(englishWords.moreActions).first);
      await tap(tester, find.text(englishWords.playlistDelete));
      await tap(tester, find.text(englishWords.delete));
      expect(mine(), isEmpty);
      // What AI made is still there.
      expect(find.widgetWithText(ListTile, 'Joy'), findsOneWidget);
    });
  });
}
