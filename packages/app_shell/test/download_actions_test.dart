import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_shell/src/pages/auto_download_settings_page.dart';
import 'package:app_shell/src/router/downloads_route.dart';
import 'package:app_shell/src/widgets/download_actions.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import 'support/shell_harness.dart';

/// The download bindings the shells share: taps become download-service
/// calls, with the bulk caps and confirmations users rely on.

class _Harness {
  _Harness({
    List<Lecture> lectures = const [],
    FakeDownloadService? downloads,
    AppSettings settings = const AppSettings(),
  }) : content = FakeContent(lectures),
       downloads = downloads ?? FakeDownloadService(),
       userState = MemoryUserState(settings: settings);

  final FakeContent content;
  final FakeDownloadService downloads;
  final MemoryUserState userState;
  final locations = FakeDownloadSettingsRepository();
  late GoRouter router;

  /// Pumps [home] at `/`, with the Downloads routes beside it.
  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    double width = 390,
  }) async {
    phoneView(tester, width: width);
    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => Scaffold(body: Center(child: home)),
        ),
        downloadsRoute(),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        userStateDataSourceProvider.overrideWithValue(userState),
        contentDataSourceProvider.overrideWithValue(content),
        playbackProvider.overrideWith(StubPlayback.new),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        downloadSettingsRepositoryProvider.overrideWithValue(locations),
        downloadsSupportedProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
  }
}

/// A button that runs [startBulkDownload] over [items].
Widget _bulkButton(
  List<DownloadItem> items,
  Future<Lecture?> Function(String id) lectureFor, {
  bool announce = true,
}) => Consumer(
  builder: (context, ref, _) {
    // Download state is read, not watched, by startBulkDownload: its one
    // caller (GroupDownloadBar) keeps it loaded by watching it.
    ref.watch(downloadIndexProvider);
    return ElevatedButton(
      onPressed:
          () => startBulkDownload(
            context,
            ref,
            items: items,
            lectureFor: lectureFor,
            announce: announce,
          ),
      child: const Text('Go'),
    );
  },
);

List<DownloadItem> _items(Iterable<Lecture> lectures) =>
    downloadItemsOf(lectures);

final _snackBar = find.byType(SnackBar);

void main() {
  group('LectureDownloadButton', () {
    testWidgets('with an id only, loads the class from the catalog and '
        'queues it', (tester) async {
      final h = _Harness(lectures: [lec('a')]);
      await h.pump(tester, const LectureDownloadButton(lectureId: 'a'));
      await tester.tap(find.byTooltip('Download'));
      await settle(tester);
      expect(h.content.requested, ['a']);
      expect(h.downloads.downloaded, ['a']);
      expect(_snackBar, findsNothing);
      // Now in progress: the button offers Cancel.
      expect(find.byTooltip('Cancel download (0%)'), findsOneWidget);
    });

    for (final (name, id) in [
      ('the catalog throws', 'missing'),
      ('the class has no media', 'silent'),
    ]) {
      testWidgets('when $name, says it couldn\'t and queues nothing', (
        tester,
      ) async {
        final h = _Harness(lectures: [lec('silent', media: false)]);
        await h.pump(tester, LectureDownloadButton(lectureId: id));
        await tester.tap(find.byTooltip('Download'));
        await settle(tester);
        expect(h.downloads.downloaded, isEmpty);
        expect(find.text("Couldn't download this class"), findsOneWidget);
      });
    }

    testWidgets("an automatic download shows as not downloaded; Download "
        "makes it the user's", (tester) async {
      final a = lec('a');
      final h = _Harness(
        downloads: FakeDownloadService(initial: [record('a', auto: true)]),
      );
      await h.pump(tester, LectureDownloadButton(lectureId: 'a', lecture: a));
      expect(find.byTooltip('Download Class a'), findsOneWidget);

      await tester.tap(find.byTooltip('Download Class a'));
      await settle(tester);
      expect(h.downloads.requests, [(id: 'a', auto: false, wifiOnly: false)]);
      expect(h.downloads.records.single.isAuto, isFalse);
      // The file was already there: it is the user's download now.
      expect(find.byTooltip('Downloaded Class a'), findsOneWidget);
      expect(h.content.requested, isEmpty, reason: 'lecture was given');
    });

    testWidgets('Cancel cancels a download in progress', (tester) async {
      final h = _Harness(
        downloads: FakeDownloadService(
          initial: [record('b', inProgress: true)],
        ),
      );
      await h.pump(
        tester,
        LectureDownloadButton(lectureId: 'b', lecture: lec('b')),
      );
      await tester.tap(find.byTooltip('Cancel download Class b (0%)'));
      await settle(tester);
      expect(h.downloads.cancelled, ['b']);
      expect(h.downloads.deleted, isEmpty);
      expect(find.byTooltip('Download Class b'), findsOneWidget);
    });

    testWidgets('Remove download deletes a finished one', (tester) async {
      final h = _Harness(
        downloads: FakeDownloadService(initial: [record('c')]),
      );
      await h.pump(
        tester,
        LectureDownloadButton(lectureId: 'c', lecture: lec('c')),
      );
      await tester.tap(find.byTooltip('Downloaded Class c'));
      await settle(tester);
      await tester.tap(find.text('Remove download'));
      await settle(tester);
      expect(h.downloads.deleted, ['c']);
      expect(h.downloads.cancelled, isEmpty);
      expect(find.byTooltip('Download Class c'), findsOneWidget);
    });
  });

  group('startBulkDownload', () {
    testWidgets('5 or fewer: queues without asking, announces, and View '
        'opens Downloads', (tester) async {
      final lectures = [for (var i = 1; i <= 5; i++) lec('l$i')];
      final h = _Harness(lectures: lectures);
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));

      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(h.downloads.downloaded, ['l1', 'l2', 'l3', 'l4', 'l5']);
      expect(find.text('Downloading 5 classes'), findsOneWidget);

      await tester.tap(find.text('View'));
      await settle(tester);
      expect(find.byKey(TestKeys.page('downloads')), findsOneWidget);
    });

    testWidgets('one class says "Downloading 1 class"; ones already '
        'downloaded are skipped', (tester) async {
      final lectures = [lec('a'), lec('b')];
      final h = _Harness(
        lectures: lectures,
        downloads: FakeDownloadService(initial: [record('a')]),
      );
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));
      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(h.downloads.downloaded, ['b']);
      expect(find.text('Downloading 1 class'), findsOneWidget);
    });

    testWidgets('nothing left to download does nothing', (tester) async {
      final lectures = [lec('a')];
      final h = _Harness(
        lectures: lectures,
        downloads: FakeDownloadService(initial: [record('a')]),
      );
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));
      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(h.downloads.downloaded, isEmpty);
      expect(_snackBar, findsNothing);
    });

    testWidgets('more than 5 asks first; Cancel queues nothing', (
      tester,
    ) async {
      final lectures = [for (var i = 1; i <= 6; i++) lec('l$i')];
      final h = _Harness(lectures: lectures);
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));

      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(find.text('Download 6 classes?'), findsOneWidget);
      // 6 × 10 min.
      expect(find.text('About 1 h of audio.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(h.downloads.downloaded, isEmpty);
      expect(_snackBar, findsNothing);
    });

    testWidgets('more than the cap: the dialog mentions the rest and only '
        'the first $kBulkDownloadCap, in order, are queued', (tester) async {
      final lectures = [
        for (var i = 1; i <= kBulkDownloadCap + 5; i++) lec('l$i'),
      ];
      final h = _Harness(lectures: lectures);
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));

      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(find.text('Download $kBulkDownloadCap classes?'), findsOneWidget);
      expect(
        find.textContaining(
          "${kBulkDownloadCap + 5} classes here aren't downloaded yet. "
          'This downloads the first $kBulkDownloadCap',
        ),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Download'));
      await settle(tester);
      expect(h.downloads.downloaded, [
        for (var i = 1; i <= kBulkDownloadCap; i++) 'l$i',
      ]);
      expect(
        find.text('Downloading $kBulkDownloadCap classes'),
        findsOneWidget,
      );
    });

    testWidgets("every class failing to load says so, with no View", (
      tester,
    ) async {
      final lectures = [lec('a'), lec('b', media: false)];
      final h = _Harness(lectures: [lec('b', media: false)]);
      // 'a' throws (not in the catalog), 'b' has no media.
      await h.pump(tester, _bulkButton(_items(lectures), h.content.getLecture));
      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(h.downloads.downloaded, isEmpty);
      expect(find.text("Couldn't start the downloads"), findsOneWidget);
      expect(find.text('View'), findsNothing);
    });

    testWidgets('announce false shows no snackbar', (tester) async {
      final lectures = [lec('a'), lec('b')];
      final h = _Harness(lectures: lectures);
      await h.pump(
        tester,
        _bulkButton(_items(lectures), h.content.getLecture, announce: false),
      );
      await tester.tap(find.text('Go'));
      await settle(tester);
      expect(h.downloads.downloaded, ['a', 'b']);
      expect(_snackBar, findsNothing);
    });
  });

  group('GroupDownloadBar', () {
    Widget bar(_Harness h, List<Lecture> lectures) => GroupDownloadBar(
      title: 'Group',
      items: _items(lectures),
      lectureFor: h.content.getLecture,
    );

    testWidgets('Remove all asks first; Cancel removes nothing, Remove '
        "deletes the group's downloads and nothing else", (tester) async {
      final lectures = [lec('a'), lec('b')];
      final h = _Harness(
        lectures: lectures,
        downloads: FakeDownloadService(
          initial: [record('a'), record('b'), record('x', auto: true)],
        ),
      );
      await h.pump(tester, bar(h, lectures));
      expect(find.text('All 2 downloaded'), findsOneWidget);

      Future<void> openRemove() async {
        await tester.tap(find.byTooltip('Downloaded'));
        await settle(tester);
        await tester.tap(find.text('Remove all 2'));
        await settle(tester);
        expect(find.text('Remove 2 downloads?'), findsOneWidget);
      }

      await openRemove();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(h.downloads.deleted, isEmpty);
      expect(h.downloads.records, hasLength(3));

      await openRemove();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await settle(tester);
      expect(h.downloads.deleted, ['a', 'b']);
      expect(h.downloads.cancelled, isEmpty);
      expect(h.downloads.removedAuto, isEmpty);
      expect(h.downloads.records.map((r) => r.lectureId), ['x']);
    });

    testWidgets('Cancel cancels the group\'s downloads in progress, never an '
        'automatic one', (tester) async {
      final lectures = [lec('a'), lec('b'), lec('c')];
      final h = _Harness(
        lectures: lectures,
        downloads: FakeDownloadService(
          initial: [
            record('a'),
            record('b', inProgress: true),
            record('c', auto: true, inProgress: true),
          ],
        ),
      );
      await h.pump(tester, bar(h, lectures));
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(h.downloads.cancelled, ['b']);
      expect(h.downloads.deleted, isEmpty);
      expect(h.downloads.records.map((r) => r.lectureId), ['a', 'c']);
    });

    testWidgets('a group partly downloaded automatically offers to download '
        'those classes for the user', (tester) async {
      final lectures = [lec('a'), lec('b')];
      final h = _Harness(
        lectures: lectures,
        downloads: FakeDownloadService(
          initial: [record('a'), record('b', auto: true)],
        ),
      );
      await h.pump(tester, bar(h, lectures));
      await tester.tap(find.text('Download 1 more'));
      await settle(tester);
      expect(h.downloads.requests, [(id: 'b', auto: false, wifiOnly: false)]);
      expect(h.downloads.records.every((r) => !r.isAuto), isTrue);
      expect(find.text('All 2 downloaded'), findsOneWidget);
    });
  });

  group('DownloadsPage', () {
    testWidgets('Delete all asks first and deletes only finished downloads', (
      tester,
    ) async {
      final h = _Harness(
        downloads: FakeDownloadService(
          initial: [
            record('a', day: 1),
            record('b', day: 2),
            record('c', inProgress: true),
          ],
        ),
      );
      await h.pump(tester, const SizedBox());
      h.router.push(downloadsPath);
      await settle(tester);
      expect(find.text('Downloading (1)'), findsOneWidget);
      expect(find.text('2 classes'), findsOneWidget);

      await tester.tap(find.text('Delete all'));
      await settle(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(h.downloads.deleted, isEmpty);

      await tester.tap(find.text('Delete all'));
      await settle(tester);
      expect(find.text('Remove 2 downloads?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await settle(tester);
      // Newest first, as listed.
      expect(h.downloads.deleted, ['b', 'a']);
      expect(h.downloads.cancelled, isEmpty);
      expect(h.downloads.records.map((r) => r.lectureId), ['c']);
      expect(find.text('Downloading (1)'), findsOneWidget);
      expect(find.text('No downloads yet.'), findsOneWidget);
    });

    testWidgets('no location section unless the service supports one', (
      tester,
    ) async {
      final h = _Harness();
      await h.pump(tester, const SizedBox());
      h.router.push(downloadsPath);
      await settle(tester);
      expect(find.text('Download location'), findsNothing);
      expect(find.text('Change'), findsNothing);
    });

    testWidgets('location: Change shows the picked folder; Use app storage '
        'clears it', (tester) async {
      final downloads = _PickingDownloadService();
      final h = _Harness(downloads: downloads);
      downloads.locations = h.locations;
      // The test font is wider than real ones: room for both buttons.
      await h.pump(tester, const SizedBox(), width: 600);
      h.router.push(downloadsPath);
      await settle(tester);
      expect(find.text('Download location'), findsOneWidget);
      expect(find.text('App storage (default)'), findsOneWidget);
      expect(find.text('Use app storage'), findsNothing);

      await tester.tap(find.text('Change'));
      await settle(tester);
      expect(find.text('My Music'), findsOneWidget);
      expect(find.text('App storage (default)'), findsNothing);

      await tester.tap(find.text('Use app storage'));
      await settle(tester);
      expect(h.locations.getLocationUri(), isNull);
      expect(find.text('App storage (default)'), findsOneWidget);
      expect(find.text('Use app storage'), findsNothing);
    });

    testWidgets('Use app storage clears a stored folder through the '
        'service and the tile follows', (tester) async {
      final downloads = _PickingDownloadService();
      final h = _Harness(downloads: downloads);
      downloads.locations = h.locations;
      await h.locations.setLocation('content://music', name: 'My Music');
      await h.pump(tester, const SizedBox(), width: 600);
      h.router.push(downloadsPath);
      await settle(tester);
      expect(find.text('My Music'), findsOneWidget);

      await tester.tap(find.text('Use app storage'));
      await settle(tester);
      expect(downloads.locationClears, 1);
      expect(find.text('App storage (default)'), findsOneWidget);
      expect(find.text('My Music'), findsNothing);
    });

    testWidgets('Cancel all cancels through the service, only downloads in '
        'progress', (tester) async {
      final h = _Harness(
        downloads: FakeDownloadService(
          initial: [
            record('a'),
            record('b', inProgress: true),
            record('c', inProgress: true),
          ],
        ),
      );
      await h.pump(tester, const SizedBox());
      h.router.push(downloadsPath);
      await settle(tester);
      await tester.tap(find.text('Cancel all'));
      await settle(tester);
      expect(h.downloads.cancelled, ['b', 'c']);
      expect(h.downloads.deleted, isEmpty);
      expect(find.text('Downloading (2)'), findsNothing);
      expect(find.text('1 class'), findsOneWidget);
    });

    testWidgets("a finished download's size shows in MB; nothing when the "
        'service has none', (tester) async {
      final h = _Harness(
        downloads: FakeDownloadService(
          initial: [record('a', day: 2), record('b', day: 1)],
        )..sizes['a'] = 12898468,
      );
      await h.pump(tester, const SizedBox());
      h.router.push(downloadsPath);
      await settle(tester);
      expect(find.text('12.3 MB'), findsOneWidget);
      final tileB = tester.widget<ListTile>(
        find.widgetWithText(ListTile, 'Class b'),
      );
      expect(
        find.descendant(of: find.byWidget(tileB), matching: find.text('')),
        findsOneWidget,
      );
    });

    testWidgets('a cancelled pick changes nothing', (tester) async {
      final downloads = _PickingDownloadService()..picks = false;
      final h = _Harness(downloads: downloads);
      downloads.locations = h.locations;
      // The test font is wider than real ones: room for both buttons.
      await h.pump(tester, const SizedBox(), width: 600);
      h.router.push(downloadsPath);
      await settle(tester);
      await tester.tap(find.text('Change'));
      await settle(tester);
      expect(find.text('App storage (default)'), findsOneWidget);
    });
  });

  group('AutoDownloadsEntry', () {
    Future<void> pumpEntry(WidgetTester tester, AppSettings settings) =>
        _Harness(
          settings: settings,
        ).pump(tester, AutoDownloadsEntry(onTap: () {}));

    String subtitle(WidgetTester tester) =>
        (tester
                    .widget<ListTile>(find.byKey(TestKeys.autoDownloadsEntry))
                    .subtitle!
                as Text)
            .data!;

    testWidgets('Off while off', (tester) async {
      await pumpEntry(tester, const AppSettings(autoDownload: false));
      expect(subtitle(tester), 'Off');
    });

    testWidgets('while on: ahead, kept and Wi-Fi only', (tester) async {
      await pumpEntry(
        tester,
        const AppSettings(
          autoDownload: true,
          autoDownloadLookAhead: 2,
          autoDownloadMaxKept: 10,
          autoDownloadWifiOnly: true,
        ),
      );
      expect(subtitle(tester), 'On · 2 ahead · keeps up to 10 · Wi-Fi only');
    });

    testWidgets('ahead is capped below what is kept; Wi-Fi only omitted '
        'when off', (tester) async {
      await pumpEntry(
        tester,
        const AppSettings(
          autoDownload: true,
          autoDownloadLookAhead: 5,
          autoDownloadMaxKept: 3,
          autoDownloadWifiOnly: false,
        ),
      );
      expect(subtitle(tester), 'On · 2 ahead · keeps up to 3');
    });
  });

  group('AutoDownloadSettingsPage', () {
    Future<_Harness> open(WidgetTester tester) async {
      final h = _Harness(
        downloads: FakeDownloadService(
          initial: [
            record('mine'),
            record('auto1', auto: true),
            record('auto2', auto: true, inProgress: true),
          ],
        ),
      );
      await h.pump(tester, const SizedBox());
      h.router.push(autoDownloadsPath);
      await settle(tester);
      expect(find.byKey(TestKeys.page('autoDownloads')), findsOneWidget);
      expect(find.text('Remove automatic downloads (2)'), findsOneWidget);
      await tester.tap(find.byKey(TestKeys.removeAutoDownloads));
      await settle(tester);
      expect(find.text('Remove 2 downloads?'), findsOneWidget);
      return h;
    }

    testWidgets('Remove automatic downloads, confirmed, removes them and '
        "keeps the user's", (tester) async {
      final h = await open(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await settle(tester);
      expect(h.downloads.removedAuto, ['auto1', 'auto2']);
      expect(h.downloads.deleted, isEmpty);
      expect(h.downloads.records.map((r) => r.lectureId), ['mine']);
      expect(find.text('Remove automatic downloads (0)'), findsOneWidget);
    });

    testWidgets('Cancel keeps them', (tester) async {
      final h = await open(tester);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await settle(tester);
      expect(h.downloads.removedAuto, isEmpty);
      expect(h.downloads.records, hasLength(3));
      expect(find.text('Remove automatic downloads (2)'), findsOneWidget);
    });
  });
}

/// Offers a custom location; [pickLocation] stores "My Music" in
/// [locations] (as the real service does) unless [picks] is false.
class _PickingDownloadService extends FakeDownloadService {
  bool picks = true;

  @override
  bool get supportsCustomLocation => true;

  @override
  Future<bool> pickLocation() async {
    if (!picks) return false;
    await locations!.setLocation('content://music', name: 'My Music');
    return true;
  }
}
