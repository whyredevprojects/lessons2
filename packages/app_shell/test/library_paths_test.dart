import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/lecture_library.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// Ids are catalog values (real class ids are file names): every link to a
/// library page carries its id encoded, and the page gets it back as is.

const _awkward = [
  '28 - Chap- 12-5- Tzimtzum-Reshimu (M).mp3',
  'a/b',
  'what?',
  'hash#tag',
  '100% sure',
  'already%20encoded',
];

/// [FakeContent] with one section listing [lectures].
class _Content extends FakeContent {
  _Content(super.lectures);

  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) async => [
    if (target == const UserTarget.navigationTag('odd ids/here'))
      for (final l in lectures.values) NavigationChild.lecture(l),
  ];

  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) async =>
      const [];
}

Future<GoRouter> _pump(WidgetTester tester) async {
  phoneView(tester);
  final downloads = FakeDownloadService();
  final container = ProviderContainer(
    overrides: [
      userStateDataSourceProvider.overrideWithValue(MemoryUserState()),
      contentDataSourceProvider.overrideWithValue(
        _Content([for (final id in _awkward) lec(id)]),
      ),
      playbackProvider.overrideWith(StubPlayback.new),
      downloadServiceProvider.overrideWithValue(downloads),
      allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
      downloadSettingsRepositoryProvider.overrideWithValue(
        FakeDownloadSettingsRepository(),
      ),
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
  return router;
}

void main() {
  test('each id is one encoded path segment', () {
    expect(
      LibraryPaths.lecture(_awkward.first),
      '/lecture/28%20-%20Chap-%2012-5-%20Tzimtzum-Reshimu%20(M).mp3',
    );
    expect(LibraryPaths.series('a/b'), '/series/a%2Fb');
    expect(LibraryPaths.navigationTag('what?'), '/nav/what%3F');
    expect(LibraryPaths.metaTag('hash#tag'), '/meta/hash%23tag');
    expect(
      LibraryPaths.target(const UserTarget.lecture('100% sure')),
      '/lecture/100%25%20sure',
    );
  });

  testWidgets('every route gets its id back unchanged', (tester) async {
    final router = await _pump(tester);
    for (final id in _awkward) {
      for (final (target, param) in [
        (UserTarget.lecture(id), 'lectureId'),
        (UserTarget.series(id), 'seriesId'),
        (UserTarget.navigationTag(id), 'tagId'),
        (UserTarget.metaTag(id), 'metaId'),
      ]) {
        final match = router.configuration.findMatch(
          Uri.parse(LibraryPaths.target(target)),
        );
        expect(match.isError, isFalse, reason: '$target');
        expect(match.pathParameters[param], id, reason: '$target');
      }
    }
  });

  for (final id in _awkward) {
    testWidgets('class "$id" opens by go and by a tap in a list', (
      tester,
    ) async {
      final router = await _pump(tester);
      router.go(LibraryPaths.lecture(id));
      await settle(tester);
      expect(router.state.pathParameters['lectureId'], id);
      expect(find.text('Class $id'), findsWidgets);

      router.go(LibraryPaths.navigationTag('odd ids/here'));
      await settle(tester);
      final tile = find.byKey(TestKeys.navigationChildTile('lecture:$id'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await settle(tester);
      expect(router.state.pathParameters['lectureId'], id);
      expect(find.text('Class $id'), findsWidgets);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(router.state.pathParameters['tagId'], 'odd ids/here');
    });
  }

  testWidgets('an unencoded deep link with spaces still opens', (tester) async {
    final router = await _pump(tester);
    router.go('/lecture/28 - Chap- 12-5- Tzimtzum-Reshimu (M).mp3');
    await settle(tester);
    expect(find.text('Class ${_awkward.first}'), findsWidgets);
  });
}
