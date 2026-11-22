import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_sections/text_sections.dart';
import 'package:text_shell/text_shell_plugin.dart';

TextLine _line(String id, String text) => TextLine(id: id, text: text);

void main() {
  group('flattenChapter', () {
    test('numbers sections hierarchically, keeps own lines, skips empties', () {
      final chapter = <TextNode>[
        TextNode(
          label: 'הקדמה',
          children: [
            _line('a', 'אחת1'),
            _line('b', 'שתים'),
            TextNode(children: [_line('c', 'שלש')]),
            // Neither lines nor label: skipped but numbered (1.2), children
            // listed.
            TextNode(
              children: [
                TextNode(label: ' עמוק ', children: [_line('d', 'ארבע')]),
              ],
            ),
          ],
        ),
        // Label only.
        TextNode(
          label: 'דוגמא',
          children: [
            TextNode(children: [_line('e', 'חמש')]),
          ],
        ),
      ];
      final out = flattenChapter(chapter);
      expect(
        [for (final s in out) s.number],
        ['1', '1.1', '1.2.1', '2', '2.1'],
      );
      expect([for (final s in out) s.depth], [1, 2, 3, 1, 2]);
      expect(out[0].label, 'הקדמה');
      expect(out[0].lines, const [
        ReaderLine('a', 'אחת'),
        ReaderLine('b', 'שתים'),
      ]);
      expect(out[0].isParagraphs, isTrue);
      expect(out[1].label, isNull);
      expect(out[1].isParagraphs, isFalse);
      expect(out[2].label, 'עמוק');
      expect(out[3].labelOnly, isTrue);
      expect(out[4].lines.single.id, 'e');
    });

    test('an empty chapter flattens to nothing', () {
      expect(flattenChapter(const []), isEmpty);
    });

    test('lists the same lines, in the same order, as chapterParagraphs (the '
        'reader\'s line order)', () {
      List<String> flat(List<TextNode> c) => [
        for (final s in flattenChapter(c))
          for (final l in s.lines) l.id,
      ];
      List<String> plain(List<TextNode> c) => [
        for (final g in chapterParagraphs(c))
          for (final l in g.lines) l.id,
      ];
      final interleaved = <TextNode>[
        TextNode(
          label: 'א',
          children: [
            _line('a', 'אחת'),
            TextNode(children: [_line('b', 'שתים')]),
            _line('c', 'שלש'),
            TextNode(
              children: [
                TextNode(label: 'ב', children: [_line('d', 'ארבע')]),
                _line('e', 'חמש'),
              ],
            ),
          ],
        ),
        const TextNode(label: 'ג', children: []),
        TextNode(children: [_line('f', 'שש')]),
      ];
      final fixture = <TextNode>[
        TextNode(
          label: 'הקדמה',
          children: [
            _line('l0', 'שורה'),
            _line('l1', 'שורה'),
            for (var i = 2; i < 30; i++)
              TextNode(children: [_line('l$i', 'שורה')]),
          ],
        ),
      ];
      for (final c in [interleaved, fixture]) {
        expect(plain(c), flat(c));
        expect(
          [for (final s in flattenChapter(c)) s.label],
          [for (final g in chapterParagraphs(c)) g.semanticLabel],
        );
      }
      expect(plain(interleaved), ['a', 'c', 'b', 'e', 'd', 'f']);
    });
  });

  group('chapterHasLabels', () {
    test('finds a label nested deep in the tree', () {
      expect(
        chapterHasLabels([
          TextNode(
            children: [
              _line('a', 'אחת'),
              TextNode(
                children: [
                  TextNode(label: 'עמוק', children: [_line('b', 'שתים')]),
                ],
              ),
            ],
          ),
        ]),
        isTrue,
      );
    });

    test('a chapter of unlabelled lines has none', () {
      expect(
        chapterHasLabels([
          TextNode(children: [_line('a', 'אחת')]),
          TextNode(children: [_line('b', 'שתים')]),
        ]),
        isFalse,
      );
      expect(chapterHasLabels(const []), isFalse);
    });

    test('a blank label does not count, as in flattenChapter', () {
      expect(
        chapterHasLabels([
          TextNode(label: '  ', children: [_line('a', 'אחת')]),
        ]),
        isFalse,
      );
    });
  });
}
