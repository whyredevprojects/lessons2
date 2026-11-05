import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  test('formatLength rounds to minutes', () {
    expect(formatLength(20), '0 min');
    expect(formatLength(45 * 60 + 29), '45 min');
    expect(formatLength(59 * 60 + 30), '1 h');
    expect(formatLength(65 * 60), '1 h 5 min');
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
}
