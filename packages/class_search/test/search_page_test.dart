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

void main() {
  late _Source source;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    _loaded.clear();
    final mock = MockContentDataSource();
    source = _Source([await mock.getLecture(_aLecture)]);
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
}
