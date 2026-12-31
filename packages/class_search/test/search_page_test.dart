import 'dart:async';

import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:class_search/class_search.dart';
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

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
  ({int inside, int all})? covered;
  var answer = Completer<List<FoundMoment>>();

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
  Future<List<FoundMoment>> moments(String text) {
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
            appBarActions: const [SearchButton()],
            pages: [classSearchRoute()],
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
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
  }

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

  testWidgets('a place in a class opens it and plays from there', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'how to be happy');
    source.answer.complete([
      for (var i = 0; i < 12; i++)
        FoundMoment(
          lecture: source.lectures.first,
          at: Duration(seconds: 65 * (i + 1)),
          title: 'Moment $i',
        ),
    ]);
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
    source.answer = Completer()..complete(const []);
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
    first.complete([
      FoundMoment(
        lecture: source.lectures.first,
        at: Duration.zero,
        title: 'Old',
      ),
    ]);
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
    expect(find.text('Reported. Thank you.'), findsOneWidget);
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
    });
  }

  testWidgets('no answers to be had, nothing about them', (tester) async {
    await pump(tester, withAnswers: (a) => a.stand = null);
    await type(tester, 'how to be happy');
    await tester.pump();
    expect(find.textContaining('AI'), findsNothing);
  });
}
