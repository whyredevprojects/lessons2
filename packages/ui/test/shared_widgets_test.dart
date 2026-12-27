import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

void main() {
  test('formatLength rounds to minutes', () {
    expect(formatLength(englishWords, 20), '0 min');
    expect(formatLength(englishWords, 45 * 60 + 29), '45 min');
    expect(formatLength(englishWords, 59 * 60 + 30), '1 h');
    expect(formatLength(englishWords, 65 * 60), '1 h 5 min');
  });

  test('formatSpeed drops a whole speed\'s decimals', () {
    expect(playbackSpeeds.map(formatSpeed), [
      '0.75×',
      '1×',
      '1.25×',
      '1.5×',
      '2×',
    ]);
  });

  group('LectureLengthWithDownloadMark.orNull', () {
    test('null with no length and no mark', () {
      expect(LectureLengthWithDownloadMark.orNull(durationSeconds: 0), isNull);
      expect(
        LectureLengthWithDownloadMark.orNull(
          durationSeconds: 0,
          status: DownloadStatus.notDownloaded,
        ),
        isNull,
      );
    });

    testWidgets('a plain length when not marked', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: LectureLengthWithDownloadMark.orNull(
            durationSeconds: 600,
            status: DownloadStatus.notDownloaded,
          ),
        ),
      );
      expect(find.text('10 min'), findsOneWidget);
      expect(find.byType(Row), findsNothing);
    });

    testWidgets("the class's own subtitle over the length", (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: LectureLengthWithDownloadMark.orNull(
              subtitle: 'Perek 2',
              durationSeconds: 600,
            ),
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('Perek 2')).dy,
        lessThan(tester.getTopLeft(find.text('10 min')).dy),
      );
    });

    testWidgets('the mark alone when the length is unknown', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: LectureLengthWithDownloadMark.orNull(
              durationSeconds: 0,
              status: DownloadStatus.downloaded,
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.offline_pin), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });
  });

  testWidgets('NavigationTagScreen: classes are one to a line on a wide '
      'screen, however long the title', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final title = 'A long title ' * 12;
    await tester.pumpWidget(
      MaterialApp(
        home: Material(
          child: NavigationTagScreen(
            onChildTapped: (_) {},
            children: [
              for (final (i, t) in [
                title,
                'Short',
                'Short',
                'Next row',
              ].indexed)
                NavigationChild.lecture(
                  Lecture(id: '$i', title: t, durationSeconds: 600),
                ),
            ],
          ),
        ),
      ),
    );
    final long = tester.getRect(find.text(title));
    final next = tester.getRect(find.text('Short').first);
    expect(next.top, greaterThan(long.bottom));
    expect(next.left, long.left);
  });

  testWidgets(
    'NavigationTagScreen: a two-line name fits its tile in the grid',
    (tester) async {
      tester.view.physicalSize = const Size(1032, 1376);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: NavigationTagScreen(
              onChildTapped: (_) {},
              children: [
                for (final i in [1, 2, 3])
                  NavigationChild.subTag(
                    NavigationTag(
                      id: '$i',
                      title: 'Shaar HaYichud VehaEmunah, the second part',
                      description: '910 classes',
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      final tile = tester.getRect(find.byType(Card).first);
      final under = tester.getRect(find.text('910 classes').first);
      expect(under.bottom, lessThan(tile.bottom));
    },
  );
}
