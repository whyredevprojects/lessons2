import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/pages/chapter_reader_page.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart';

/// Downloads are reachable from the text: the app bar's Downloads action
/// opens the page over the shell, and Back returns to the reader.

final _chapter = <TextNode>[
  TextNode(
    children: [const TextLine(id: 'l1', text: 'שורה א')],
  ),
];

class _Source implements TextSource {
  @override
  Future<List<String>> chapterKeys() async => ['chapter_01'];

  @override
  Future<Chapter> chapter(String key) async => _chapter;

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => null;
}

class _UserState implements UserStateDataSource {
  @override
  AppSettings get appSettings => const AppSettings();

  @override
  Stream<AppSettings> watchAppSettings() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Playback extends PlaybackNotifier {
  @override
  PlaybackState build() => const PlaybackState();

  @override
  Future<void> restoreLast() async {}
}

Future<GoRouter> _pumpShell(
  WidgetTester tester,
  FakeDownloadService downloads,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = MemoryTextSettingsStore();
  await settings.write(
    const TextSettings(lastRead: ReadingPlace('chapter_01')),
  );
  final container = ProviderContainer(
    overrides: [
      ...textShellOverrides(source: _Source(), settings: settings, title: 'T'),
      userStateDataSourceProvider.overrideWithValue(_UserState()),
      playbackProvider.overrideWith(_Playback.new),
      downloadServiceProvider.overrideWithValue(downloads),
      allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
      downloadSettingsRepositoryProvider.overrideWithValue(
        FakeDownloadSettingsRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  final router = container.read(textRouterProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

final _downloadsPage = find.byKey(TestKeys.page('downloads'));

/// Lets transitions finish while queued downloads spin (never settles).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the reader has a Downloads action; Back returns to the text', (
    tester,
  ) async {
    await _pumpShell(tester, FakeDownloadService());
    expect(find.byType(ChapterReaderPage), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.downloadsAction));
    await tester.pumpAndSettle();
    expect(_downloadsPage, findsOneWidget);
    expect(find.text('No downloads yet.'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_downloadsPage, findsNothing);
    expect(find.byType(ChapterReaderPage), findsOneWidget);
  });

  testWidgets('the action counts downloads in progress, listed on the page '
      'with Cancel all', (tester) async {
    final downloads = FakeDownloadService();
    await _pumpShell(tester, downloads);
    for (final id in ['a', 'b']) {
      await downloads.download(
        Lecture(id: id, title: 'Class $id', durationSeconds: 60),
      );
    }
    await _settle(tester);
    expect(
      find.descendant(
        of: find.byKey(TestKeys.downloadsAction),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(TestKeys.downloadsAction));
    await _settle(tester);
    expect(find.text('Downloading (2)'), findsOneWidget);
    await tester.tap(find.text('Cancel all'));
    await _settle(tester);
    expect(downloads.cancelled, ['a', 'b']);
    expect(find.text('Downloading (2)'), findsNothing);
  });

  testWidgets('the old download settings path opens Downloads', (tester) async {
    final router = await _pumpShell(tester, FakeDownloadService());
    router.go('/settings/downloads');
    await tester.pumpAndSettle();
    expect(_downloadsPage, findsOneWidget);
  });

  testWidgets('automatic downloads are not shown or counted; their settings '
      'open from the top of Downloads and remove only them', (tester) async {
    Lecture lec(String id) =>
        Lecture(id: id, title: 'Class $id', durationSeconds: 60);
    final downloads = FakeDownloadService();
    await downloads.download(lec('mine'));
    await downloads.download(lec('auto1'), auto: true);
    await downloads.download(lec('auto2'), auto: true);
    downloads
      ..finish('mine')
      ..finish('auto1');
    await _pumpShell(tester, downloads);
    // The automatic download in progress isn't counted on the action.
    expect(
      find.descendant(
        of: find.byKey(TestKeys.downloadsAction),
        matching: find.text('1'),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(TestKeys.downloadsAction));
    await tester.pumpAndSettle();
    expect(find.text('Class mine'), findsOneWidget);
    expect(find.text('Class auto1'), findsNothing);
    expect(find.text('Class auto2'), findsNothing);
    expect(find.text('Downloading (1)'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(TestKeys.autoDownloadsEntry),
        matching: find.text('Off'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(TestKeys.autoDownloadsEntry));
    await tester.pumpAndSettle();
    expect(find.byKey(TestKeys.page('autoDownloads')), findsOneWidget);
    expect(find.text('Remove automatic downloads (2)'), findsOneWidget);

    await tester.tap(find.byKey(TestKeys.removeAutoDownloads));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(downloads.removedAuto, ['auto1', 'auto2']);
    expect(downloads.records.map((r) => r.lectureId), ['mine']);
    expect(find.text('Remove automatic downloads (0)'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_downloadsPage, findsOneWidget);
    expect(find.text('Class mine'), findsOneWidget);
  });
}
