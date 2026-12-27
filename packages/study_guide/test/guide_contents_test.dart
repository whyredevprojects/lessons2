import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

Map<String, Object?> _block(
  String kind, {
  String? title,
  bool join = false,
  String lecture = 'A',
  double? start,
}) => {
  'kind': kind,
  'text': 'Text of $kind',
  'title': ?title,
  if (join) 'join': true,
  'audio': [
    {'lecture': lecture, 'start': ?start, 'end': ?start},
  ],
};

/// A guide of [sections], each a list of passages' blocks, through the
/// published parser.
StudyGuide _guide(List<List<List<Map<String, Object?>>>> sections) =>
    parseStudyGuide(
      jsonEncode({
        'schemaVersion': 1,
        'series': 's',
        'chapter': 'chapter_01',
        'title': 'T',
        'status': 'draft',
        'overview': 'O',
        'sections': [
          for (final (s, passages) in sections.indexed)
            {
              'title': 'Section $s',
              'summary': 'In short.',
              'passages': [
                for (final (p, blocks) in passages.indexed)
                  {
                    'lines': ['l$s.$p'],
                    'blocks': blocks,
                  },
              ],
            },
        ],
      }),
    );

/// [c] in short: per section its entries as "kind:title[blocks]".
List<List<String>> _short(GuideContents c) => [
  for (final s in c.sections)
    [for (final e in s.entries) '${e.kind.name}:${e.title}${e.blocks}'],
];

void main() {
  group('on chapter 9', () {
    final guide = chapter09();
    final lectures = const [class058, class059];
    final contents = GuideContents.of(guide, lectures);

    test('one section row per section, in order, with its start', () {
      expect(
        [for (final s in contents.sections) s.title],
        [for (final s in guide.sections) s.title],
      );
      for (final (i, s) in contents.sections.indexed) {
        final start = sectionStart(guide.sections[i], lectures);
        expect(s.section, i);
        expect(s.start?.lecture, start?.lecture);
        expect(s.start?.start, start?.start);
      }
    });

    test('entries: only its titled meshalim, stories and digressions, in '
        'order, from their first block', () {
      expect(_short(contents), [
        <String>[],
        ['mashal:The film in the projector[4]'],
        <String>[],
        <String>[],
      ]);
      final film = contents.sections[1].entries.single;
      expect(film.start?.lecture, guide.blocks[4].main!.lecture);
      expect(film.start?.start, guide.blocks[4].main!.start);
      expect(contents.rowCount, 5);
    });

    test('rowAt: the entry of a block in one, else its section', () {
      expect(contents.rowAt(4), (section: 1, entry: 0));
      expect(contents.rowAt(3), (section: 1, entry: null));
      expect(contents.rowAt(9), (section: 3, entry: null));
      expect(contents.rowAt(null), isNull);
      expect(contents.rowAt(99), isNull);
      expect(
        contents.entryOf((section: 1, entry: 0))?.title,
        'The film in the projector',
      );
      expect(contents.entryOf((section: 1, entry: null)), isNull);
    });

    test('pill text: the class and the time in a guide of two classes', () {
      expect(
        contents.pillText(
          englishWords,
          const StudyGuideAudio(lecture: class059, start: 845),
        ),
        'Class 2 · 14:05',
      );
      expect(
        contents.pillText(
          englishWords,
          const StudyGuideAudio(lecture: 'other', start: 7),
        ),
        'Class 3 · 0:07',
      );
      expect(
        contents.pillText(
          englishWords,
          const StudyGuideAudio(lecture: class058),
        ),
        isNull,
      );
      expect(contents.pillText(englishWords, null), isNull);
      final one = GuideContents.of(guide, const [class058]);
      expect(
        one.pillText(
          englishWords,
          const StudyGuideAudio(lecture: class058, start: 845),
        ),
        '14:05',
      );
    });
  });

  group('merging and skipping', () {
    test('the same kind and title run on into one entry, across other '
        'blocks and passages, never across sections', () {
      final c = GuideContents.of(
        _guide([
          [
            [
              _block('mashal', title: 'Mountain', start: 10),
              _block('explanation'),
              _block('mashal', title: 'Mountain', start: 30),
            ],
            [_block('mashal', title: 'Mountain', join: true, start: 40)],
          ],
          [
            [_block('mashal', title: 'Mountain', start: 50)],
          ],
        ]),
        const ['A'],
      );
      expect(_short(c), [
        ['mashal:Mountain[0, 2, 3]'],
        ['mashal:Mountain[4]'],
      ]);
      expect(c.sections[0].entries.single.start?.start, 10);
      // The second block of the run is the same entry; the explanation
      // between is the section's.
      expect(c.rowAt(2), (section: 0, entry: 0));
      expect(c.rowAt(3), (section: 0, entry: 0));
      expect(c.rowAt(1), (section: 0, entry: null));
    });

    test('another title, even running on in the paragraph, is another '
        'entry; so is another kind of the same title', () {
      final c = GuideContents.of(
        _guide([
          [
            [
              _block('mashal', title: 'Who got me the orange'),
              _block('mashal', title: 'Columbo finds the culprit', join: true),
              _block('story', title: 'Columbo finds the culprit'),
              _block('mashal', title: 'Who got me the orange'),
            ],
          ],
        ]),
        const ['A'],
      );
      expect(_short(c), [
        [
          'mashal:Who got me the orange[0]',
          'mashal:Columbo finds the culprit[1]',
          'story:Columbo finds the culprit[2]',
          'mashal:Who got me the orange[3]',
        ],
      ]);
    });

    test('an untitled one running on continues the entry; one that '
        'doesn\'t, a titled aside and other kinds aren\'t listed', () {
      final c = GuideContents.of(
        _guide([
          [
            [
              _block('digression', title: 'The aquifer'),
              _block('digression', join: true),
              _block('mashal'),
              _block('aside', title: 'A titled aside'),
              _block('story', join: true),
              _block('keyPoint', title: 'Not listed'),
            ],
          ],
        ]),
        const ['A'],
      );
      expect(_short(c), [
        ['digression:The aquifer[0, 1]'],
      ]);
      expect(c.rowAt(2), (section: 0, entry: null));
      expect(c.rowAt(3), (section: 0, entry: null));
    });

    test('an entry without a start has none; a section without blocks is '
        'a row alone', () {
      final c = GuideContents.of(
        _guide([
          [
            [_block('story', title: 'Bilaam\'s donkey')],
          ],
          [<Map<String, Object?>>[]],
        ]),
        const ['A'],
      );
      expect(c.sections[0].entries.single.start?.start, isNull);
      expect(c.startOf((section: 0, entry: 0))?.start, isNull);
      expect(c.sections[1].entries, isEmpty);
      expect(c.rowCount, 3);
    });
  });
}
