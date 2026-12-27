import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell_testing.dart';
import 'package:ui/ui.dart' show TestKeys;

/// Records what it was asked to do with.
class _Action extends ChaptersAction {
  _Action(this.did);

  final List<ChapterPick> did;

  @override
  IconData get icon => Icons.star;

  @override
  String label(
    AppLocalizations words, {
    bool ofPart = false,
    bool on = false,
  }) => ofPart ? 'All' : 'Picked';

  @override
  Future<bool> run(BuildContext context, WidgetRef ref, ChapterPick c) async {
    did.add(c);
    return true;
  }
}

class _Plugin extends ReaderPlugin {
  const _Plugin(this.contentsActions);

  @override
  String get id => 'test';

  @override
  final List<ChaptersAction> contentsActions;
}

ContentsChapter _chapter(String key, int number) =>
    ContentsChapter(key: key, name: 'Chapter $number', number: number);

final _library = TextLibrary([
  ContentsNode(
    id: 'rambam',
    name: 'Rambam',
    nodes: [
      ContentsNode(id: 'shema', name: 'Shema', chapters: [_chapter('s1', 1)]),
    ],
    chapters: [_chapter('r1', 1), _chapter('r2', 2)],
  ),
]);

void main() {
  testWidgets('a part, and parts and numbered chapters picked from it', (
    tester,
  ) async {
    final did = <ChapterPick>[];
    final router = GoRouter(
      initialLocation: contentsLocationOf('rambam'),
      routes: [
        ShellRoute(
          builder: (_, _, child) => Scaffold(body: child),
          routes: [libraryRoute()],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...textReaderOverrides(
            source: FakeTextSource(text: const [], keys: _library.chapterKeys),
            plugins: [
              _Plugin([_Action(did)]),
            ],
          ),
          ...textLibraryOverrides((_) => _library),
          contentDataSourceProvider.overrideWithValue(FakeContent()),
          playbackProvider.overrideWith(FakeReaderPlayback.new),
          userStateDataSourceProvider.overrideWithValue(
            FakeUserStateDataSource(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('All'));
    expect(did.single.partId, 'rambam');
    expect(did.single.keys, ['s1', 'r1', 'r2']);
    // What later follows the part is told the same.
    final container = ProviderScope.containerOf(
      tester.element(find.text('All')),
    );
    expect(
      await container.read(partChaptersProvider('rambam').future),
      did.single.keys,
    );

    // The number card, then the part.
    await tester.longPress(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(TestKeys.pickable('part:shema')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Picked'));
    await tester.pumpAndSettle();
    expect(did.last.partId, isNull);
    expect(did.last.partIds, {'shema'});
    expect(did.last.single, {'r2'});
    expect(did.last.name, 'Rambam');
    expect(did.last.keys, ['s1', 'r2'], reason: 'in the contents\' order');
    expect(find.byKey(TestKeys.pickingBar), findsNothing);
  });
}

String contentsLocationOf(String id) => '${TextRoutes.home}/in/$id';
