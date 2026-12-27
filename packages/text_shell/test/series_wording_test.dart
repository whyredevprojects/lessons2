import 'package:flutter/widgets.dart' show ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_testing.dart';

import 'support/find_words.dart';

ChapterAlignmentsLecture _lecture(String id, String series) =>
    ChapterAlignmentsLecture(
      id: id,
      url: '',
      title: 'Class $id',
      seriesId: series,
      series: series,
      part: '',
      durationSeconds: 600,
      alignment: '',
    );

void main() {
  testWidgets("an app's words for its series, where they aren't teachers", (
    tester,
  ) async {
    final container = await readerTestContainer(
      text: const [
        TextNode(
          children: [
            TextLine(id: 'l1', text: 'שורה ראשונה'),
            TextLine(id: 'l2', text: 'שורה שניה'),
          ],
        ),
      ],
      alignments: ChapterAlignments(
        chapter: 'chapter_01',
        lectures: [_lecture('A', 'English'), _lecture('B', 'Yiddish')],
        lines: const [
          ChapterAlignmentsLine(
            lineId: 'l1',
            refs: [
              ChapterAlignmentsRef(
                lecture: 0,
                startSeconds: 1,
                endSeconds: 5,
                confidence: 1,
              ),
            ],
          ),
          ChapterAlignmentsLine(
            lineId: 'l2',
            refs: [
              ChapterAlignmentsRef(
                lecture: 1,
                startSeconds: 1,
                endSeconds: 5,
                confidence: 1,
              ),
            ],
          ),
        ],
      ),
      overrides: [
        seriesWordingProvider.overrideWithValue(
          const SeriesWording(
            name: 'Language',
            another: 'Another language',
            noneOnLine: 'Not in it',
            noneOnChapter: 'Not in it here',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(ReaderTestApp(container: container));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Language'), findsOneWidget);
    expect(find.byKey(const ValueKey('reader-teacher')), findsOneWidget);
    await tester.tap(find.byType(LinePlayButton).last);
    await tester.pump();
    await tester.pump();
    expect(findWords('Not in it; playing Yiddish: Class B.'), findsOneWidget);
  });
}
