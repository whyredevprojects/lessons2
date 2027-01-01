import 'dart:async';

import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_search/class_search.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// The search in a lecture-library app, by taps.

const _aLecture = 'lec1';
final _loaded = <(String, Duration?)>[];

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
  }) async => _loaded.add((lecture.id, startAt));
}

class _Source implements ClassSearchSource {
  _Source(this.lectures);

  final List<Lecture> lectures;
  final asked = <String>[];

  @override
  String? hint;

  @override
  ({int inside, int all})? covered;
  var answer = Completer<FoundInside>();

  @override
  List<FoundPage> pages(String text) => [
    if (text == 'reb')
      const FoundPage(
        target: UserTarget.navigationTag('x'),
        title: 'Reb A',
        count: 12,
      ),
  ];

  @override
  FoundClasses classes(String text) => text == 'reb'
      ? FoundClasses(30, (i) => lectures.first.copyWith(title: 'Title $i'))
      : FoundClasses.none;

  @override
  Future<FoundInside> moments(String text) {
    asked.add(text);
    return answer.future;
  }
}

class _Answers implements ClassAnswers {
  _Answers(this.lecture);

  final Lecture lecture;
  AnswersNow? stand = const AnswersNow(signedIn: true, leftToday: 5);
  AnswerRefusal? refuse;
  final asked = <String>[];
  int signIns = 0;
  bool reports = false;
  final reported = <(String, String)>[];
  List<SavedAnswer> had = [];
  bool deletes = true;
  final deleted = <int?>[];

  SavedAnswer before(int id, String question, {bool reported = false}) =>
      SavedAnswer(
        id: id,
        at: DateTime(2026, 12, id),
        question: question,
        reported: reported,
        answer: ClassAnswer(
          paragraphs: [
            [(text: 'Said of $question', source: null)],
          ],
          sources: const [],
          key: 'k$id',
        ),
      );

  @override
  Future<List<SavedAnswer>> saved() async => had;

  @override
  Future<bool> deleteSaved(int? id) async {
    deleted.add(id);
    return deletes;
  }

  Uri? link;
  final shared = <int>[];
  bool takesDown = true;

  @override
  Future<Uri?> share(int id) async {
    shared.add(id);
    return link;
  }

  @override
  Future<bool> unshare(int id) async => takesDown;

  @override
  Future<AnswersNow?> now() async => stand;

  @override
  Future<ClassAnswer> ask(String text) async {
    asked.add(text);
    if (refuse case final why?) throw AnswerRefused(why);
    const at = Duration(seconds: 65);
    return ClassAnswer(
      paragraphs: const [
        [
          (text: 'Joy breaks walls', source: null),
          (text: '', source: 1),
          (text: ' and gives life', source: null),
          (text: '', source: 2),
        ],
      ],
      sources: [
        AnswerSource(
          number: 1,
          at: at,
          title: 'On joy',
          moment: FoundMoment(lecture: lecture, at: at, title: 'On joy'),
        ),
        const AnswerSource(number: 2, at: at, title: 'A newer class'),
      ],
      key: 'k',
      saved: (id: 31, at: DateTime(2026, 12, 31)),
    );
  }

  @override
  Future<bool> report(String text, String key) async {
    reported.add((text, key));
    return reports;
  }

  @override
  String get contact => 'us@example.org';

  @override
  Uri? get ownAi => Uri.parse('https://example.org/ai');

  @override
  void signIn(BuildContext context) => signIns++;
}

void main() {
  late _Source source;
  _Answers? answers;

  setUp(() => answers = null);

  Future<void> pump(
    WidgetTester tester, {
    void Function(_Answers)? withAnswers,
    ({int inside, int all})? covered,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _loaded.clear();
    final mock = MockContentDataSource();
    source = _Source([await mock.getLecture(_aLecture)]);
    source.covered = covered;
    if (withAnswers != null) {
      withAnswers(answers = _Answers(source.lectures.first));
    }
    final downloads = FakeDownloadService();
    final container = ProviderContainer(
      retry: appRetry,
      overrides: [
        contentDataSourceProvider.overrideWithValue(mock),
        userStateDataSourceProvider.overrideWithValue(
          FakeUserStateDataSource(),
        ),
        playbackProvider.overrideWith(_Player.new),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(
          FakeDownloadSettingsRepository(),
        ),
        libraryConfigProvider.overrideWithValue(
          LibraryConfig(
            tabs: [classSearchTab()],
            slimNavigation: true,
            contact: 'us@example.org',
          ),
        ),
        classSearchSourceProvider.overrideWithValue(source),
        classAnswersProvider.overrideWithValue(answers),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: interfaceDelegates,
          routerConfig: container.read(appRouterProvider),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.navSearch));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  String shown(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('the tab opens on what it can do, without the keyboard; a second '
      'tap goes to the box', (tester) async {
    await pump(tester, withAnswers: (_) {});
    expect(find.text('Search inside the classes'), findsOne);
    expect(find.textContaining('AI can also write'), findsOne);
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.byKey(TestKeys.navSearch));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a question to try is asked with a tap', (tester) async {
    await pump(tester);
    expect(find.textContaining('AI can also write'), findsNothing);
    await tester.tap(find.text('Why did Hashem create the world?'));
    await tester.pump();
    expect(source.asked, ['Why did Hashem create the world?']);
  });

  testWidgets('Back from a class returns to the results, and the tab keeps '
      'them', (tester) async {
    await pump(tester);
    await type(tester, 'reb');
    source.answer.complete(const FoundInside([]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title 0'));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.page('lecture')).hitTestable(), findsOne);
    await tester.tap(find.byKey(TestKeys.appBarBack));
    await tester.pumpAndSettle();
    expect(find.text('Title 0').hitTestable(), findsOne);
    expect(shown(tester), 'reb');

    await tester.tap(find.byKey(TestKeys.navHome));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.navSearch));
    await tester.pumpAndSettle();
    expect(shown(tester), 'reb');
    expect(source.asked, ['reb']);
  });

  testWidgets('Favorites, from the menu, open over the class and go back to '
      'it', (tester) async {
    await pump(tester);
    expect(find.byKey(TestKeys.navFavorites), findsNothing);
    expect(find.byKey(TestKeys.downloadsAction), findsNothing);
    await type(tester, 'reb');
    source.answer.complete(const FoundInside([]));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title 0'));
    await tester.pumpAndSettle();
    // The menu is there beside Back.
    await tester.tap(find.byKey(TestKeys.menuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.menuFavorites));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.page('favorites')).hitTestable(), findsOne);
    await back(tester);
    expect(find.byKey(TestKeys.page('lecture')).hitTestable(), findsOne);
    await back(tester);
    expect(find.text('Title 0').hitTestable(), findsOne);
  });

  testWidgets('names at once; the server once the typing rests', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 're');
    await type(tester, 'reb');
    expect(find.textContaining('Reb A'), findsOneWidget);
    expect(find.text('Title 0'), findsOneWidget);
    expect(find.text('Title 4'), findsNothing);
    expect(source.asked, isEmpty);
    await tester.pump(const Duration(milliseconds: 600));
    expect(source.asked, ['reb']);
    await tester.tap(find.text('All 30 classes'));
    await tester.pump();
    expect(find.text('Title 4'), findsOneWidget);
  });

  testWidgets(
    'says how much can be searched inside, until something is typed',
    (tester) async {
      await pump(tester, covered: (inside: 6361, all: 57600));
      expect(
        find.textContaining('6,361 of 57,600 classes so far (11%)'),
        findsOne,
      );
      expect(find.textContaining('a few months'), findsOne);
      await type(tester, 'reb');
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );

  testWidgets('says nothing of it when the app does not know', (tester) async {
    await pump(tester);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('an app can say what to type in its own words', (tester) async {
    await pump(tester);
    source.hint = 'A parsha';
    await type(tester, 'r');
    expect(find.text('A parsha'), findsOneWidget);
    expect(find.textContaining('A teacher, a sefer'), findsNothing);
  });

  testWidgets('a place in a class opens it and plays from there', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'how to be happy');
    source.answer.complete(
      FoundInside([
        for (var i = 0; i < 12; i++)
          FoundMoment(
            lecture: source.lectures.first,
            at: Duration(seconds: 65 * (i + 1)),
            title: 'Moment $i',
          ),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.textContaining('Found by AI'), findsOneWidget);
    await tester.tap(find.textContaining('Moment 1'));
    await tester.pumpAndSettle();
    expect(_loaded, [(_aLecture, const Duration(seconds: 130))]);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('with no connection it says so, and can be tried again', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'how to be happy');
    source.answer.future.ignore();
    source.answer.completeError(Exception('offline'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.textContaining('needs an internet connection'), findsOneWidget);
    source.answer = Completer()..complete(const FoundInside([]));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Nothing close to this'), findsOneWidget);
  });

  testWidgets('an answer to what was asked before is not shown', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'happy');
    await tester.pump(const Duration(milliseconds: 600));
    final first = source.answer;
    source.answer = Completer();
    await type(tester, 'teshuva');
    await tester.pump(const Duration(milliseconds: 600));
    first.complete(
      FoundInside([
        FoundMoment(
          lecture: source.lectures.first,
          at: Duration.zero,
          title: 'Old',
        ),
      ]),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Old'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('answers only when tapped, and plays its sources', (
    tester,
  ) async {
    await pump(tester, withAnswers: (_) {});
    await type(tester, 'how to be happy');
    await tester.pump();
    expect(find.text('5 left today'), findsOneWidget);
    expect(find.textContaining('sent to Claude'), findsOneWidget);
    expect(answers!.asked, isEmpty);
    await tester.tap(find.text('Answer with AI'));
    await tester.pump();
    await tester.pump();
    expect(answers!.asked, ['how to be happy']);
    expect(find.textContaining('Written by AI'), findsOneWidget);
    expect(find.text('On joy'), findsOneWidget);
    // A class this app doesn't have yet is named, and plays nothing.
    await tester.tap(find.text('A newer class'));
    await tester.pump();
    expect(_loaded, isEmpty);
    await tester.tap(find.text('1').first);
    await tester.pump();
    expect(_loaded, [(_aLecture, const Duration(seconds: 65))]);
  });

  testWidgets('an answer can be reported', (tester) async {
    await pump(tester, withAnswers: (_) {});
    await type(tester, 'how to be happy');
    await tester.pump();
    await tester.tap(find.text('Answer with AI'));
    await tester.pump();
    await tester.pump();
    // Beside the button, what to report and the address to write to.
    expect(find.textContaining('us@example.org'), findsOne);
    final report = find.text('Report this answer');
    await tester.ensureVisible(report);
    await tester.tap(report);
    await tester.pump();
    expect(find.textContaining('didn’t go through'), findsOneWidget);
    answers!.reports = true;
    await tester.ensureVisible(report);
    await tester.tap(report);
    await tester.pump();
    expect(find.textContaining('Reported. Thank you.'), findsOneWidget);
    expect(report, findsNothing);
    expect(answers!.reported, List.filled(2, ('how to be happy', 'k')));
  });

  testWidgets('an answer goes away with its question', (tester) async {
    await pump(tester, withAnswers: (_) {});
    await type(tester, 'how to be happy');
    await tester.pump();
    await tester.tap(find.text('Answer with AI'));
    await tester.pump();
    await tester.pump();
    await type(tester, 'teshuva');
    await tester.pump();
    expect(find.text('On joy'), findsNothing);
    expect(find.text('Answer with AI'), findsOneWidget);
  });

  testWidgets('offers the sign-in, and says when answers are back', (
    tester,
  ) async {
    await pump(
      tester,
      withAnswers: (a) => a.stand = const AnswersNow(signedIn: false),
    );
    await type(tester, 'how to be happy');
    await tester.pump();
    await tester.tap(find.text('Sign in for an answer with AI'));
    expect(answers!.signIns, 1);
  });

  testWidgets('a refusal is said in words', (tester) async {
    await pump(tester, withAnswers: (a) => a.refuse = AnswerRefusal.userDay);
    await type(tester, 'how to be happy');
    await tester.pump();
    await tester.tap(find.text('Answer with AI'));
    await tester.pump();
    await tester.pump();
    expect(
      find.textContaining('You have used all your AI answers for today'),
      findsOneWidget,
    );
    expect(find.text('Answer with AI'), findsNothing);
  });

  for (final (why, says) in [
    (AnswerRefusal.day, 'Today’s AI answers are used up'),
    (AnswerRefusal.month, 'This month’s AI answers are used up'),
    (AnswerRefusal.userDay, 'all your AI answers for today'),
    (AnswerRefusal.userMonth, 'all your AI answers for this month'),
  ]) {
    testWidgets('run out (${why.name}): why, until when, and what else', (
      tester,
    ) async {
      await pump(
        tester,
        withAnswers: (a) => a.stand = AnswersNow(signedIn: true, why: why),
      );
      await type(tester, 'how to be happy');
      await tester.pump();
      expect(find.textContaining(says), findsOneWidget);
      expect(find.textContaining('There will be more from'), findsOneWidget);
      expect(find.textContaining('example.org/ai'), findsOneWidget);
      // Only who used up their own is asked about more.
      expect(
        find.textContaining('us@example.org'),
        why.name.startsWith('user') ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets('no answers to be had, nothing about them', (tester) async {
    await pump(tester, withAnswers: (a) => a.stand = null);
    await type(tester, 'how to be happy');
    await tester.pump();
    expect(find.textContaining('AI'), findsNothing);
  });

  group('what was asked before', () {
    const questions = [
      'what is joy',
      'מהי תפילה',
      'what is bittul',
      'who am I',
    ];
    void had(_Answers a) =>
        a.had = [for (final (i, q) in questions.indexed) a.before(28 - i, q)];

    testWidgets('opens with its answer, at no cost, and back leads to it', (
      tester,
    ) async {
      await pump(tester, withAnswers: had);
      expect(find.text('Your recent questions'), findsOne);
      expect(find.text('Dec 28'), findsOne);
      expect(find.textContaining('who am I'), findsNothing);
      expect(find.text('Delete all'), findsNothing);
      await tester.tap(find.text('All 4 questions'));
      await tester.pump();
      expect(find.text('Delete all'), findsOne);
      await tester.tap(find.textContaining('who am I'));
      await tester.pump();
      expect(find.text('Said of who am I'), findsOne);
      expect(
        find.text('Your saved answer from Dec 25. Kept until Jan 24.'),
        findsOne,
      );
      expect(find.text('Answer with AI'), findsNothing);
      expect(source.asked, ['who am I']);
      expect(answers!.asked, isEmpty);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Your recent questions'), findsOne);
      expect(find.textContaining('who am I'), findsOne);
      // And from there out of the search, as always.
      source.answer.complete(const FoundInside([]));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('one on this week\u2019s parsha is there under its name', (
      tester,
    ) async {
      const name = 'What is said in Parshas Shemos?';
      await pump(tester, withAnswers: (a) => a.had = [a.before(28, name)]);
      source.answer.complete(const FoundInside([], searchedFor: name));
      await type(tester, 'What is said in this week\u2019s parsha?');
      await tester.pump();
      expect(find.text('Said of $name'), findsNothing);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(find.textContaining('Searched for:'), findsOne);
      expect(find.text('Said of $name'), findsOne);
      // The next search is about something else.
      source.answer = Completer();
      await type(tester, 'joy');
      await tester.pump();
      expect(find.text('Said of $name'), findsNothing);
    });

    testWidgets('is there for whoever types it again', (tester) async {
      await pump(tester, withAnswers: had);
      await type(tester, '"What is JOY?"');
      await tester.pump();
      expect(find.text('Said of what is joy'), findsOne);
      await type(tester, 'What is joy for');
      await tester.pump();
      expect(find.text('Said of what is joy'), findsNothing);
      expect(find.text('Answer with AI'), findsOne);
      expect(find.textContaining('saved for you for 30 days'), findsOne);
    });

    testWidgets('is deleted once the server has done it', (tester) async {
      await pump(
        tester,
        withAnswers: (a) {
          had(a);
          a.had.length = 2;
          a.deletes = false;
        },
      );
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.text('Delete this question and its answer?'), findsOne);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(answers!.deleted, isEmpty);
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pump();
      expect(find.textContaining('Not deleted'), findsOne);
      answers!.deletes = true;
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.textContaining('what is joy'), findsNothing);
      expect(find.text('Deleted.'), findsOne);
      expect(answers!.deleted, [28, 28]);
      // The one that is left has no "all".
      expect(find.text('Delete all'), findsNothing);
    });

    testWidgets('is deleted all together', (tester) async {
      await pump(
        tester,
        withAnswers: (a) {
          had(a);
          a.had.length = 2;
        },
      );
      await tester.tap(find.text('Delete all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(answers!.deleted, [null]);
      expect(find.text('Your recent questions'), findsNothing);
    });

    testWidgets('is made public once that is confirmed, and taken down', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      Future<void> tap(Finder what) async {
        await tester.ensureVisible(what);
        await tester.tap(what);
        await tester.pumpAndSettle();
      }

      await pump(tester, withAnswers: had);
      source.answer.complete(const FoundInside([]));
      await tap(find.textContaining('what is joy'));
      await tap(find.text('Share this answer'));
      expect(find.text('Make this answer public?'), findsOne);
      expect(find.textContaining('Anyone with the link'), findsOne);
      await tap(find.text('Cancel'));
      expect(answers!.shared, isEmpty);
      await tap(find.text('Share this answer'));
      await tap(find.text('Create link'));
      expect(find.textContaining('The link wasn’t made'), findsOne);
      answers!.link = Uri.parse('https://example.org/a/x');
      await tap(find.text('Create link'));
      expect(answers!.shared, [28, 28]);
      expect(find.text('https://example.org/a/x'), findsOne);
      await tap(find.text('Copy link'));
      expect(copied, ['https://example.org/a/x']);
      await tap(find.text('Close'));
      expect(find.textContaining('Kept while it’s public.'), findsOne);
      // Listed as that, with what deleting it does.
      await tap(find.byTooltip('Clear'));
      expect(find.textContaining('Public ones stay'), findsOne);
      await tap(find.byIcon(Icons.delete_outline).first);
      expect(find.textContaining('Public links to them'), findsOne);
      await tap(find.text('Cancel'));
      await tap(find.textContaining('what is joy'));
      // The link is there already: nothing to confirm.
      await tap(find.text('Share this answer'));
      expect(find.text('Your link is ready'), findsOne);
      await tap(find.text('Close'));
      await tap(find.text('Take down'));
      await tap(find.text('Take down').last);
      expect(find.textContaining('Kept until'), findsOne);
      expect(find.textContaining('Public: anyone'), findsNothing);
    });

    testWidgets('are shared from the list, but not one that was reported', (
      tester,
    ) async {
      await pump(
        tester,
        withAnswers: (a) => a
          ..had = [
            a.before(28, 'what is joy'),
            a.before(27, 'what is fear', reported: true),
          ]
          ..link = Uri.parse('https://example.org/a/x'),
      );
      expect(find.byTooltip(RegExp('^Share the answer')), findsOne);
      await tester.tap(find.byTooltip(RegExp('^Share the answer')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create link'));
      await tester.pumpAndSettle();
      expect(answers!.shared, [28]);
      expect(find.text('https://example.org/a/x'), findsOne);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Public ones stay'), findsOne);
    });

    testWidgets('has a new answer on top, and one that was reported marked', (
      tester,
    ) async {
      await pump(tester, withAnswers: (a) => a.reports = true);
      expect(find.text('Your recent questions'), findsNothing);
      await type(tester, 'how to be happy');
      await tester.pump();
      await tester.tap(find.text('Answer with AI'));
      await tester.pump();
      await tester.pump();
      final report = find.text('Report this answer');
      await tester.ensureVisible(report);
      await tester.pump();
      await tester.tap(report);
      await tester.pump();
      await tester.tap(find.byTooltip('Clear'));
      await tester.pump();
      await tester.tap(find.textContaining('how to be happy'));
      await tester.pump();
      expect(find.textContaining('Your own copy stays'), findsOne);
      await tester.pump();
      final again = find.text('Ask again');
      await tester.ensureVisible(again);
      await tester.pump();
      await tester.tap(again);
      await tester.pump();
      await tester.pump();
      expect(answers!.asked, hasLength(2));
      expect(find.textContaining('Your own copy stays'), findsNothing);
      expect(report, findsOne);
    });
  });
}
