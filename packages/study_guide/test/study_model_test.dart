import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

void main() {
  group('the chapter export', () {
    final guide = chapter09();

    test('reads the trimmed chapter 9 guide', () {
      expect(guide.series, 'markel-advanced');
      expect(guide.chapter, 'chapter_09');
      expect(guide.status, StudyGuideStatus.draft);
      expect(guide.provenance!.method, StudyGuideProvenanceMethod.generated);
      expect(guide.isStale, isFalse);
      expect(guide.title, startsWith('"I have not changed"'));
      expect(
        guide.overviewText.plain,
        startsWith('The earlier chapters showed'),
      );
      expect(guide.sections, hasLength(4));
      expect(guide.blocks, hasLength(10));
      // Flattened once per guide.
      expect(identical(guide.blocks, guide.blocks), isTrue);
      final first = guide.sections.first.passages.first;
      expect(first.lines, ['5ep26cuz', 'mhpqr22q', 'nhop5aai', 'ectxlaeg']);
      // He reads the opening without translating it: the Hebrew alone.
      final opening = first.phraseList.first;
      expect(opening.he, startsWith('(ט) אך הנה לכאורה'));
      expect(opening.enText, isNull);
      expect(opening.audio, isNull);
      expect(opening.lines, ['5ep26cuz', 'mhpqr22q']);
      final translated = first.phraseList[1];
      expect(translated.he, startsWith('הרי אם בבחינת מלכות דעשיה'));
      expect(
        translated.enText!.plain,
        startsWith('So how could it be? If in Malchus'),
      );
      expect(
        translated.audio,
        const StudyGuideAudio(lecture: class058, start: 39.7, end: 59.22),
      );
      expect(translated.lines, ['nhop5aai', 'ectxlaeg']);
      final block = first.blocks.single;
      expect(block.kind, StudyGuideBlockKind.explanation);
      expect(
        block.main,
        const StudyGuideAudio(lecture: class058, start: 7.5, end: 59.22),
      );
      expect(block.joins, isFalse);
    });

    test('titles, questions and kinds', () {
      final mashal = guide.blocks[4];
      expect(mashal.kind, StudyGuideBlockKind.mashal);
      expect(mashal.title, 'The film in the projector');
      final question = guide.blocks[9];
      expect(question.kind, StudyGuideBlockKind.question);
      expect(question.questionText, isNotNull);
      expect(question.askedBy, StudyGuideBlockAskedBy.teacher);
      expect(guide.blocks[7].kind, StudyGuideBlockKind.recap);
      expect(guide.blocks[7].main!.lecture, class059);
    });

    test('the beta export keeps a block\'s sensitivity flag', () {
      final g = parseStudyGuide(
        jsonEncode(
          _minimalGuide(
            block: {
              'kind': 'aside',
              'text': 'as said',
              'audio': [
                {'lecture': 'L', 'start': 1, 'end': 2},
              ],
              'sensitivity': {
                'categories': ['crude'],
                'reason': 'r',
                'action': 'omit',
              },
            },
          ),
        ),
      );
      final s = g.blocks.single.sensitivity!;
      expect(s.action, StudyGuideSensitivityAction.omit);
      expect(s.categories, [StudyGuideSensitivityCategory.crude]);
    });

    test('strict: a file that doesn\'t match the schema is a '
        'FormatException, which the source reads as no guide', () {
      expect(
        () => parseStudyGuide(
          jsonEncode(
            _minimalGuide(
              block: {'kind': 'aNewKind', 'text': 'x', 'audio': <Object>[]},
            ),
          ),
        ),
        throwsFormatException,
      );
      expect(
        () => parseStudyGuide(jsonEncode({..._minimalGuide(), 'title': 7})),
        throwsFormatException,
      );
      expect(
        () => parseStudyGuide(
          jsonEncode({..._minimalGuide(), 'schemaVersion': 2}),
        ),
        throwsFormatException,
      );
      expect(() => parseStudyGuide('[]'), throwsFormatException);
      expect(() => parseStudyGuide('{'), throwsFormatException);
    });
  });

  group('the index', () {
    for (final (name, idx) in [
      ('the beta export\'s', index()),
      ('the public edition\'s', parseStudyIndex(publicIndexJson())),
    ]) {
      test('$name index lists its chapters in order, with their path', () {
        for (final s in idx.series) {
          final keys = [for (final c in s.chapters) c.chapter];
          expect(keys, [...keys]..sort());
          for (final c in s.chapters) {
            expect(c.path, 'study/${s.id}/${c.chapter}.json');
          }
        }
      });
    }

    test('the beta export has every series, the public edition only '
        'Walters\'', () {
      expect(index().series.map((s) => s.id), [
        'markel-advanced',
        'walters-original',
      ]);
      expect(parseStudyIndex(publicIndexJson()).series.map((s) => s.id), [
        'walters-original',
      ]);
    });

    test('reads a series and its chapter entries', () {
      final markel = markelOf(index());
      expect(markel.catalogSeriesId, '37');
      expect(markel.teacher, 'Rabbi Amiram Markel');
      expect(markel.chapters.map((c) => c.chapter), [
        for (var n = 1; n <= 19; n++) 'chapter_${n.toString().padLeft(2, '0')}',
      ]);
      final entry = chapterOf(markel, 'chapter_09');
      expect(entry.status, StudyIndexChapterStatus.draft);
      expect(entry.stale, isNull);
      expect(entry.lectures.map((l) => l.id), [class058, class059]);
      expect(entry.lectures.first.start, 7.5);
      expect(entry.lectures.last.end, 1264.79);
      expect(entry.lectures.last.continuesIn, isNull);
      expect(entry.lectureIndex(class059), 1);
      expect(entry.lectureIndex('other'), isNull);
      // A class that runs on into the next chapter.
      expect(
        chapterOf(markel, 'chapter_12').lectures.last.continuesIn,
        'chapter_13',
      );
    });

    test('guides of a chapter', () {
      final idx = index();
      expect(idx.guidesOf('chapter_09').single.series.id, 'markel-advanced');
      // Two series teach chapter 10: both, in the index's order.
      expect(idx.guidesOf('chapter_10').map((g) => g.series.id), [
        'markel-advanced',
        'walters-original',
      ]);
      expect(idx.guidesOf('chapter_10').first.chapterKey, 'chapter_10');
      expect(idx.guidesOf('chapter_40'), isEmpty);
    });

    test('a version other than 1, or a malformed entry, is refused', () {
      expect(
        () => parseStudyIndex('{"schemaVersion": 2, "series": []}'),
        throwsFormatException,
      );
      expect(
        () => parseStudyIndex(
          '{"schemaVersion": 1, "series": [{"id": "a", "chapters": {}}]}',
        ),
        throwsFormatException,
      );
      expect(() => parseStudyIndex('"x"'), throwsFormatException);
    });
  });
}

/// A valid guide of one passage with [block], or one plain block.
Map<String, Object?> _minimalGuide({Map<String, Object?>? block}) => {
  'schemaVersion': 1,
  'series': 's',
  'chapter': 'chapter_01',
  'title': 'T',
  'status': 'draft',
  'overview': 'O',
  'sections': [
    {
      'title': 'S',
      'summary': 'In short.',
      'passages': [
        {
          'lines': ['aaaaaaaa'],
          'blocks': [
            block ??
                {
                  'kind': 'explanation',
                  'text': 'x',
                  'audio': [
                    {'lecture': 'L'},
                  ],
                },
          ],
        },
      ],
    },
  ],
};
