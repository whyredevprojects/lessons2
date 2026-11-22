import 'package:flutter_test/flutter_test.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

void main() {
  group('the chapter export', () {
    final guide = chapter09();

    test('reads the trimmed chapter 9 guide', () {
      expect(guide.series, 'markel-advanced');
      expect(guide.chapter, 'chapter_09');
      expect(guide.status, 'draft');
      expect(guide.title, startsWith('"I have not changed"'));
      expect(guide.overview!.plain, startsWith('The earlier chapters showed'));
      expect(guide.sections, hasLength(4));
      expect(guide.blocks, hasLength(10));
      final first = guide.sections.first.passages.first;
      expect(first.lines, ['5ep26cuz', 'mhpqr22q', 'nhop5aai', 'ectxlaeg']);
      expect(first.phrases.first.he, startsWith('(ט) אך הנה לכאורה'));
      expect(first.phrases.first.en.plain, startsWith('(9) Now, at first'));
      expect(first.phrases.first.lines, ['5ep26cuz']);
      final block = first.blocks.single;
      expect(block.kind, BlockKind.explanation);
      expect(block.main!.lecture, class058);
      expect(block.main!.start, 7.5);
      expect(block.main!.end, 59.22);
    });

    test('titles, questions and kinds', () {
      final mashal = guide.blocks[4];
      expect(mashal.kind, BlockKind.mashal);
      expect(mashal.title, 'The film in the projector');
      final question = guide.blocks[9];
      expect(question.kind, BlockKind.question);
      expect(question.question, isNotNull);
      expect(question.askedBy, isNotNull);
      expect(guide.blocks[7].kind, BlockKind.recap);
      expect(guide.blocks[7].main!.lecture, class059);
    });

    test('unknown keys are ignored, malformed entries left out, wrong '
        'types read as absent', () {
      final g = StudyChapter.fromJson({
        'schemaVersion': 1,
        'chapter': 'chapter_01',
        'title': 7,
        'words': [1, 2],
        'sections': [
          'junk',
          {
            'title': 'S',
            'summary': '',
            'passages': [
              {'lines': []},
              {
                'lines': ['aaaaaaaa', 3],
                'phrases': [
                  {'he': 'א', 'en': '*a*', 'lines': 'x'},
                  {'he': 'ב'},
                ],
                'blocks': [
                  {'kind': 'newKind', 'text': 'x', 'join': 'yes'},
                  {'kind': 'mashal'},
                  {
                    'kind': 'question',
                    'text': 'answer',
                    'question': 'q?',
                    'askedBy': 'audience',
                    'join': true,
                    'audio': [
                      {'lecture': 'L', 'start': '1', 'end': 9},
                      {'start': 1},
                    ],
                    'sensitivity': {
                      'categories': ['crude'],
                      'reason': 'r',
                      'action': 'omit',
                    },
                  },
                ],
                'skip': {'reason': 'read-only'},
              },
            ],
          },
        ],
      });
      expect(g.title, '');
      expect(g.overview, isNull);
      final section = g.sections.single;
      expect(section.summary, isNull);
      final passage = section.passages.single;
      expect(passage.lines, ['aaaaaaaa']);
      expect(passage.phrases.single.lines, isEmpty);
      expect(passage.skip, PassageSkip.readOnly);
      expect(passage.blocks, hasLength(2));
      expect(passage.blocks.first.kind, BlockKind.explanation);
      expect(passage.blocks.first.join, isFalse);
      final q = passage.blocks.last;
      expect(q.askedBy, isNull);
      expect(q.join, isTrue);
      expect(q.audio.single.start, isNull);
      expect(q.audio.single.end, 9);
      expect(q.sensitivity!.omit, isTrue);
      expect(q.sensitivity!.categories, ['crude']);
    });

    test('only schema version 1, and only an object', () {
      expect(
        () => StudyChapter.fromJson({'schemaVersion': 2, 'sections': []}),
        throwsFormatException,
      );
      expect(() => StudyChapter.parse('[]'), throwsFormatException);
      expect(() => StudyChapter.parse('{'), throwsFormatException);
      expect(StudyChapter.fromJson({'sections': []}).sections, isEmpty);
    });
  });

  group('the index', () {
    final idx = index();

    test('reads the series and their chapters, leaving out entries missing '
        'what they need', () {
      expect(idx.generated, '2026-11-22T12:00:00Z');
      expect(idx.series.map((s) => s.id), ['markel-advanced']);
      final s = idx.series.single;
      expect(s.catalogSeriesId, '37');
      expect(s.teacher, 'Rabbi Amiram Markel');
      expect(s.chapters.keys, ['chapter_01', 'chapter_09', 'chapter_10']);
      final entry = s.chapters['chapter_09']!;
      expect(entry.file, 'markel-advanced/chapter_09.json');
      expect(entry.lectures.map((l) => l.id), [class058, class059]);
      expect(entry.lectures.last.continuesIn, 'chapter_10');
      expect(entry.lectures.last.end, 1264.79);
      expect(entry.lectureIndex(class059), 1);
      expect(entry.lectureIndex('other'), isNull);
    });

    test('guides of a chapter', () {
      expect(idx.guidesOf('chapter_09').single.series.id, 'markel-advanced');
      expect(idx.guidesOf('chapter_20'), isEmpty);
    });

    test('a version other than 1 is refused; none is taken as 1', () {
      expect(
        () => StudyIndex.parse('{"schemaVersion": 2, "series": []}'),
        throwsFormatException,
      );
      expect(StudyIndex.parse('{"series": "x"}').series, isEmpty);
      expect(() => StudyIndex.parse('"x"'), throwsFormatException);
    });
  });
}
