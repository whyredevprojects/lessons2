import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

void main() {
  group('BulkDownloadBar', () {
    BulkDownloadBar bar({
      int total = 12,
      int downloaded = 0,
      int downloading = 0,
      int? cap,
      VoidCallback? onDownload,
      VoidCallback? onCancel,
      VoidCallback? onRemove,
    }) => BulkDownloadBar(
      title: '$total classes listed here',
      total: total,
      downloaded: downloaded,
      downloading: downloading,
      remainingSeconds: 3600,
      caveat: "Classes in sub-sections and series aren't included.",
      cap: cap,
      onDownload: onDownload,
      onCancel: onCancel,
      onRemove: onRemove,
    );

    testWidgets('nothing downloaded: Download all, the length, the caveat', (
      tester,
    ) async {
      var tapped = 0;
      await tester.pumpWidget(_wrap(bar(onDownload: () => tapped++)));
      expect(find.text('About 1 h'), findsOneWidget);
      expect(
        find.text("Classes in sub-sections and series aren't included."),
        findsOneWidget,
      );
      await tester.tap(find.text('Download all'));
      expect(tapped, 1);
    });

    testWidgets('some downloaded: the rest', (tester) async {
      await tester.pumpWidget(_wrap(bar(downloaded: 4)));
      expect(find.text('4 of 12 downloaded'), findsOneWidget);
      expect(find.text('Download 8 more'), findsOneWidget);
    });

    testWidgets('more than the cap: the next batch', (tester) async {
      await tester.pumpWidget(_wrap(bar(total: 120, cap: 50)));
      expect(find.text('Download next 50'), findsOneWidget);
    });

    testWidgets('downloading: progress and Cancel', (tester) async {
      var cancelled = 0;
      await tester.pumpWidget(
        _wrap(bar(downloaded: 4, downloading: 3, onCancel: () => cancelled++)),
      );
      expect(find.text('Downloading… 4 of 12 downloaded'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      expect(cancelled, 1);
    });

    testWidgets('all downloaded: removal is behind a menu', (tester) async {
      var removed = 0;
      await tester.pumpWidget(
        _wrap(bar(downloaded: 12, onRemove: () => removed++)),
      );
      expect(find.text('All 12 downloaded'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.offline_pin));
      await tester.pumpAndSettle();
      expect(removed, 0);
      await tester.tap(find.text('Remove all 12'));
      await tester.pumpAndSettle();
      expect(removed, 1);
    });
  });

  testWidgets('DownloadButton: a downloaded class is removed from a menu, '
      'not on the first tap', (tester) async {
    var deleted = 0;
    await tester.pumpWidget(
      _wrap(
        DownloadButton(
          status: DownloadStatus.downloaded,
          title: 'Class A',
          onDelete: () => deleted++,
        ),
      ),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    expect(deleted, 0);
    await tester.tap(find.text('Remove download'));
    await tester.pumpAndSettle();
    expect(deleted, 1);
  });
}
