import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:app_shell/src/pages/navigation_tag_page.dart'
    show sectionDownloadBar;
import 'package:data_mock/data_mock.dart';
import 'package:data_models/data_models.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// Extra items in the lecture shell's pages, over data_mock's catalog (it
/// has an extra top-level tile `archive`, sub-tag `genesis_drafts`, series
/// `series_philosophy_unedited` and lecture `lec11` in `series1`): they sit
/// behind "More", pages of extra content say so, "More" opens when the
/// class being played is in it, and "download all" leaves them out.

/// A player with [lecture] loaded (and nothing else).
class _Loaded extends StubPlayback {
  _Loaded(this.lecture, {this.seriesId});

  final Lecture? lecture;
  final String? seriesId;

  @override
  PlaybackState build() =>
      PlaybackState(currentLecture: lecture, seriesId: seriesId);
}

final _mock = MockContentDataSource();
final _toggle = find.byKey(TestKeys.moreGroupToggle);
final _notice = find.byKey(TestKeys.extraContentNotice);
Finder _child(UserTarget t) => find.byKey(TestKeys.navigationChildTile(t.key));

/// The real router at [location], over the mock catalog.
Future<GoRouter> _pump(
  WidgetTester tester,
  String location, {
  Lecture? playing,
  String? seriesId,
}) async {
  phoneView(tester, width: 430);
  final downloads = FakeDownloadService();
  final container = ProviderContainer(
    overrides: [
      contentDataSourceProvider.overrideWithValue(_mock),
      userStateDataSourceProvider.overrideWithValue(FakeUserStateDataSource()),
      playbackProvider.overrideWith(() => _Loaded(playing, seriesId: seriesId)),
      downloadServiceProvider.overrideWithValue(downloads),
      allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
      downloadSettingsRepositoryProvider.overrideWithValue(
        FakeDownloadSettingsRepository(),
      ),
      downloadsSupportedProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  final router = container.read(appRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await settle(tester);
  router.go(location);
  await settle(tester);
  return router;
}

/// Scrolls the page on screen until [finder] is built and visible.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await settle(tester);
}

/// Scrolls to the "More" toggle (the end of the list, where [hidden] would
/// be if it were shown), checks [hidden] is not there, and opens it.
Future<void> _open(WidgetTester tester, {Finder? hidden}) async {
  await _scrollTo(tester, _toggle);
  if (hidden != null) expect(hidden, findsNothing);
  await tester.tap(_toggle);
  await settle(tester);
}

void main() {
  group('home', () {
    testWidgets('the extra tile is behind More, collapsed', (tester) async {
      await _pump(tester, '/');
      final archive = find.byKey(TestKeys.topLevelTile('top_archive'));
      await _open(tester, hidden: archive);
      expect(find.text('More (1)'), findsOneWidget);
      await _scrollTo(tester, archive);
    });

    testWidgets('More opens when the playing class is under its item', (
      tester,
    ) async {
      await _pump(tester, '/', playing: await _mock.getLecture('lec12'));
      await _scrollTo(tester, find.byKey(TestKeys.topLevelTile('top_archive')));
      expect(find.byKey(TestKeys.topLevelTile('top_archive')), findsOneWidget);
    });
  });

  group('tag page', () {
    testWidgets('the extra sub-tag is behind More; no notice', (tester) async {
      await _pump(tester, LibraryPaths.navigationTag('torah'));
      final drafts = _child(const UserTarget.navigationTag('genesis_drafts'));
      expect(_child(const UserTarget.navigationTag('genesis')), findsOneWidget);
      expect(drafts, findsNothing);
      expect(_notice, findsNothing);
      await _open(tester);
      expect(drafts, findsOneWidget);
    });

    testWidgets('More opens when the playing class is under the extra child', (
      tester,
    ) async {
      await _pump(
        tester,
        LibraryPaths.navigationTag('torah'),
        playing: await _mock.getLecture('lec13'),
      );
      expect(
        _child(const UserTarget.navigationTag('genesis_drafts')),
        findsOneWidget,
      );
    });

    testWidgets('a class outside the extras leaves More closed', (
      tester,
    ) async {
      await _pump(
        tester,
        LibraryPaths.navigationTag('torah'),
        playing: await _mock.getLecture('lec1'),
      );
      expect(
        _child(const UserTarget.navigationTag('genesis_drafts')),
        findsNothing,
      );
    });

    testWidgets('a page of extra content shows the notice above its bar', (
      tester,
    ) async {
      await _pump(tester, LibraryPaths.navigationTag('archive'));
      expect(_notice, findsOneWidget);
      expect(find.text('1 class listed here'), findsOneWidget);
      expect(
        tester.getTopLeft(_notice).dy,
        lessThan(tester.getTopLeft(find.byKey(TestKeys.bulkDownloadBar)).dy),
      );
      expect(_toggle, findsNothing);
    });
  });

  group('sectionDownloadBar', () {
    Lecture l(String id, {bool extra = false}) =>
        Lecture(id: id, title: id, durationSeconds: 60, extra: extra);
    GroupDownloadBar? bar(
      List<NavigationChild> children, {
      bool Function(NavigationChild)? isExtra,
    }) =>
        sectionDownloadBar(englishWords, children, isExtra: isExtra)
            as GroupDownloadBar?;

    test('counts and offers non-extra classes, with the More caveat', () {
      final b = bar([
        NavigationChild.lecture(l('a')),
        NavigationChild.lecture(l('b')),
        NavigationChild.lecture(l('old', extra: true)),
      ])!;
      expect(b.title, '2 classes listed here');
      expect([for (final i in b.items) i.id], ['a', 'b']);
      expect(b.caveat, "Classes under More aren't included.");
    });

    test('joins the caveats with sub-sections and series', () {
      final b = bar([
        NavigationChild.lecture(l('a')),
        NavigationChild.lecture(l('old', extra: true)),
        const NavigationChild.series(Series(id: 's', title: 's')),
      ])!;
      expect(
        b.caveat,
        "Classes in sub-sections, series and under More aren't included.",
      );
    });

    test('none when every class is extra', () {
      expect(bar([NavigationChild.lecture(l('old', extra: true))]), isNull);
    });

    test('a page of extra content offers everything', () {
      final b = bar([
        NavigationChild.lecture(l('a')),
        NavigationChild.lecture(l('old', extra: true)),
      ], isExtra: (_) => false)!;
      expect(b.title, '2 classes listed here');
      expect(b.caveat, isNull);
    });
  });

  group('series page', () {
    testWidgets('the extra class is behind More and out of the bar', (
      tester,
    ) async {
      await _pump(tester, LibraryPaths.series('series1'));
      expect(find.text('3 parts · 1 more'), findsOneWidget);
      expect(find.text('3 classes in this series'), findsOneWidget);
      expect(find.text("Classes under More aren't included."), findsOneWidget);
      expect(find.byKey(TestKeys.seriesLectureTile('lec11')), findsNothing);
      expect(_notice, findsNothing);
      await _open(
        tester,
        hidden: find.byKey(TestKeys.seriesLectureTile('lec11')),
      );
      await _scrollTo(tester, find.byKey(TestKeys.seriesLectureTile('lec11')));
    });

    testWidgets('More opens when the extra class is playing', (tester) async {
      await _pump(
        tester,
        LibraryPaths.series('series1'),
        playing: await _mock.getLecture('lec11'),
        seriesId: 'series1',
      );
      await _scrollTo(tester, find.byKey(TestKeys.seriesLectureTile('lec11')));
      expect(find.byKey(TestKeys.seriesLectureTile('lec11')), findsOneWidget);
    });

    testWidgets('an extra series shows the notice', (tester) async {
      await _pump(tester, LibraryPaths.series('series_philosophy_unedited'));
      expect(_notice, findsOneWidget);
      expect(find.text('1 class in this series'), findsOneWidget);
    });
  });

  group('lecture page', () {
    testWidgets('an extra class shows the notice', (tester) async {
      await _pump(tester, LibraryPaths.lecture('lec11'));
      expect(_notice, findsOneWidget);
    });

    testWidgets('a class under an extra tag shows the notice', (tester) async {
      await _pump(tester, LibraryPaths.lecture('lec12'));
      expect(_notice, findsOneWidget);
    });

    testWidgets('a main-list class shows none', (tester) async {
      await _pump(tester, LibraryPaths.lecture('lec4'));
      expect(_notice, findsNothing);
    });
  });

  group('meta tag page', () {
    testWidgets('children effectively extra go behind More', (tester) async {
      await _pump(tester, LibraryPaths.metaTag('speaker_cohen'));
      await settle(tester);
      await _scrollTo(tester, _toggle);
      expect(_toggle, findsOneWidget);
      await _open(
        tester,
        hidden: _child(const UserTarget.series('series_philosophy_unedited')),
      );
      await _scrollTo(
        tester,
        _child(const UserTarget.series('series_philosophy_unedited')),
      );
      await _scrollTo(tester, _child(const UserTarget.lecture('lec11')));
    });
  });
}
