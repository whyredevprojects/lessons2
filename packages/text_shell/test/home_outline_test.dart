import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/src/sections/chapter_outline.dart';
import 'package:text_shell/text_shell_plugin.dart';

TextLine _line(String id) => TextLine(id: id, text: 'text $id');

void main() {
  // 1 פתיחה        a
  // 2 (unlabelled) b
  //   2.1 משל      (label only)
  //     2.1.1 —    c
  //   2.2 נמשל     d
  // 3 סוף          (label only, nothing after)
  final chapter = <TextNode>[
    TextNode(label: 'פתיחה', children: [_line('a')]),
    TextNode(
      children: [
        _line('b'),
        TextNode(
          label: 'משל',
          children: [
            TextNode(children: [_line('c')]),
          ],
        ),
        TextNode(label: ' נמשל ', children: [_line('d')]),
      ],
    ),
    const TextNode(label: 'סוף', children: []),
  ];

  group('ChapterOutline', () {
    final outline = ChapterOutline.of(chapter);

    test('numbers labelled sections like the site, counting unlabelled '
        'ones', () {
      expect(outline.sections, const [
        OutlineSection(number: '1', label: 'פתיחה', firstLineId: 'a'),
        OutlineSection(number: '2.1', label: 'משל', firstLineId: 'c'),
        OutlineSection(number: '2.2', label: 'נמשל', firstLineId: 'd'),
        OutlineSection(number: '3', label: 'סוף'),
      ]);
      expect([for (final s in outline.sections) s.depth], [0, 1, 1, 0]);
    });

    test('top labels are the depth-0 ones', () {
      expect(outline.topLabels, ['פתיחה', 'סוף']);
    });

    test('a line\'s section is its innermost labelled ancestor', () {
      expect(outline.sectionAt('a')?.number, '1');
      expect(outline.sectionAt('b'), isNull);
      expect(outline.sectionAt('c')?.label, 'משל');
      expect(outline.sectionAt('d')?.number, '2.2');
      expect(outline.sectionAt('missing'), isNull);
    });

    test('as contents: an entry per labelled section, marked with its '
        'number; the top labels sum it up', () {
      expect(outline.entries, const [
        ContentsEntry(marker: '1', title: 'פתיחה', lineId: 'a'),
        ContentsEntry(marker: '2.1', title: 'משל', depth: 1, lineId: 'c'),
        ContentsEntry(marker: '2.2', title: 'נמשל', depth: 1, lineId: 'd'),
        ContentsEntry(marker: '3', title: 'סוף'),
      ]);
      expect(outline.summary, 'פתיחה · סוף');
      expect(outline.entryAt('c'), outline.entries[1]);
      expect(outline.entryAt('b'), isNull);
    });

    test('a label-only section starts at the next line', () {
      final o = ChapterOutline.of([
        const TextNode(label: 'כותרת', children: []),
        TextNode(children: [_line('x')]),
      ]);
      expect(o.sections.single.firstLineId, 'x');
      expect(o.sectionAt('x'), isNull);
    });

    test('an empty chapter', () {
      final o = ChapterOutline.of(const []);
      expect(o.sections, isEmpty);
      expect(o.entries, isEmpty);
      expect(o.summary, isNull);
    });
  });
}
