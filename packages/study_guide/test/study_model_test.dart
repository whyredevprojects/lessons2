import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' as published;
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

void main() {
  group('the chapter export', () {
    final guide = chapter09();

    test('reads the trimmed chapter 9 guide', () {
      expect(guide.series, 'markel-advanced');
      expect(guide.chapter, 'chapter_09');
      expect(guide.status, 'draft');
      expect(guide.provenance, 'generated');
      expect(guide.stale, isFalse);
      expect(guide.title, startsWith('"I have not changed"'));
      expect(guide.overview!.plain, startsWith('The earlier chapters showed'));
      expect(guide.sections, hasLength(4));
      expect(guide.blocks, hasLength(10));
      final first = guide.sections.first.passages.first;
      expect(first.lines, ['5ep26cuz', 'mhpqr22q', 'nhop5aai', 'ectxlaeg']);
      // He reads the opening without translating it: the Hebrew alone.
      final opening = first.phrases.first;
      expect(opening.he, startsWith('(ט) אך הנה לכאורה'));
      expect(opening.en, isNull);
      expect(opening.audio, isNull);
      expect(opening.lines, ['5ep26cuz', 'mhpqr22q']);
      final translated = first.phrases[1];
      expect(translated.he, startsWith('הרי אם בבחינת מלכות דעשיה'));
      expect(
        translated.en!.plain,
        startsWith('So how could it be? If in Malchus'),
      );
      expect(translated.audio!.lecture, class058);
      expect(translated.audio!.start, 39.7);
      expect(translated.audio!.end, 59.22);
      expect(translated.lines, ['nhop5aai', 'ectxlaeg']);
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
                  {'en': 'no Hebrew'},
                  {'he': 'ב', 'lecture': 'L', 'start': 3.5, 'end': '9'},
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
      expect(passage.phrases.map((p) => p.he), ['א', 'ב']);
      expect(passage.phrases.first.lines, isEmpty);
      expect(passage.phrases.first.audio, isNull);
      // A phrase he reads without translating: its Hebrew alone.
      expect(passage.phrases.last.en, isNull);
      expect(passage.phrases.last.audio!.lecture, 'L');
      expect(passage.phrases.last.audio!.start, 3.5);
      expect(passage.phrases.last.audio!.end, isNull);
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

    test('a phrase carries where the class gives its English', () {
      final phrase = StudyPhrase.fromJson({
        'he': 'והתירוץ לכל זה הוא ענין הצמצום',
        'en': 'The explanation is the matter of the *tzimtzum*',
        'lecture': class058,
        'start': 220.12,
        'end': 222.88,
        'lines': ['jgxhg273'],
      })!;
      expect(phrase.en!.plain, 'The explanation is the matter of the tzimtzum');
      expect(phrase.audio!.lecture, class058);
      expect(phrase.audio!.start, 220.12);
      expect(phrase.audio!.end, 222.88);
      expect(phrase.lines, ['jgxhg273']);
      final hebrewOnly = StudyPhrase.fromJson({
        'he': 'כידוע',
        'lines': ['jgxhg273'],
      })!;
      expect(hebrewOnly.en, isNull);
      expect(hebrewOnly.audio, isNull);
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

    test('reads the export\'s series and their chapters', () {
      expect(idx.generated, '2026-11-22T15:03:49.960Z');
      expect(idx.series.map((s) => s.id), [
        'markel-advanced',
        'walters-original',
      ]);
      final s = idx.series.first;
      expect(s.catalogSeriesId, '37');
      expect(s.teacher, 'Rabbi Amiram Markel');
      expect(s.chapters.keys, [
        for (var n = 1; n <= 19; n++) 'chapter_${n.toString().padLeft(2, '0')}',
      ]);
      final walters = idx.series.last;
      expect(walters.catalogSeriesId, '0');
      expect(walters.teacher, 'Rabbi Benyamin Walters');
      expect(walters.chapters.keys, ['chapter_10']);
      expect(walters.chapters['chapter_10']!.lectures, hasLength(11));
      final entry = s.chapters['chapter_09']!;
      expect(entry.file, 'markel-advanced/chapter_09.json');
      expect(entry.status, 'draft');
      expect(entry.stale, isFalse);
      expect(entry.lectures.map((l) => l.id), [class058, class059]);
      expect(entry.lectures.first.start, 7.5);
      expect(entry.lectures.last.end, 1264.79);
      expect(entry.lectures.last.continuesIn, isNull);
      expect(entry.lectureIndex(class059), 1);
      expect(entry.lectureIndex('other'), isNull);
      // A class that runs on into the next chapter.
      expect(s.chapters['chapter_12']!.lectures.last.continuesIn, 'chapter_13');
    });

    test('leaves out entries missing what they need, ignores unknown keys', () {
      final idx = StudyIndex.fromJson({
        'futureKey': {'ignored': true},
        'series': [
          {
            'id': 'a',
            'catalogSeriesId': '37',
            'chapters': {
              'chapter_09': {
                'file': 'a/chapter_09.json',
                'stale': true,
                'lectures': [
                  {'id': 'x.mp3', 'continuesIn': 'chapter_10', 'end': 'z'},
                  {'start': 3},
                ],
              },
              'chapter_11': {'status': 'draft'},
            },
          },
          {'id': 'no-catalog-series', 'chapters': {}},
          'not an object',
        ],
      });
      final s = idx.series.single;
      expect(s.chapters.keys, ['chapter_09']);
      final entry = s.chapters['chapter_09']!;
      expect(entry.stale, isTrue);
      final lecture = entry.lectures.single;
      expect(lecture.continuesIn, 'chapter_10');
      expect(lecture.end, isNull);
    });

    test('guides of a chapter', () {
      expect(idx.guidesOf('chapter_09').single.series.id, 'markel-advanced');
      // Two series teach chapter 10: both, in the index's order.
      expect(idx.guidesOf('chapter_10').map((g) => g.series.id), [
        'markel-advanced',
        'walters-original',
      ]);
      expect(idx.guidesOf('chapter_20'), isEmpty);
    });

    test(
      'reads the public edition\'s index: chapters listed with their path',
      () {
        final public = StudyIndex.parse(publicIndexJson());
        expect(public.generated, isNull);
        final walters = public.series.single;
        expect(walters.id, 'walters-original');
        expect(walters.catalogSeriesId, '0');
        // The same guides as the published package's own reading of it.
        final reference = published.parseStudyIndex(publicIndexJson());
        final chapters = reference.series.single.chapters;
        expect(walters.chapters.keys, [for (final c in chapters) c.chapter]);
        for (final c in chapters) {
          final entry = walters.chapters[c.chapter]!;
          expect(entry.file, c.path);
          expect(entry.lectures.map((l) => l.id), [
            for (final l in c.lectures) l.id,
          ]);
        }
        expect(
          public.guidesOf('chapter_01').single.entry.file,
          'study/walters-original/chapter_01.json',
        );
      },
    );

    test('a listed chapter without its key or path is left out; the first of '
        'a key wins', () {
      final idx = StudyIndex.fromJson({
        'series': [
          {
            'id': 'a',
            'catalogSeriesId': '0',
            'chapters': [
              {'chapter': 'chapter_01', 'path': 'study/a/chapter_01.json'},
              {'path': 'study/a/chapter_02.json'},
              {'chapter': 'chapter_03'},
              {'chapter': 'chapter_01', 'path': 'study/a/other.json'},
              'not an object',
            ],
          },
        ],
      });
      final chapters = idx.series.single.chapters;
      expect(chapters.keys, ['chapter_01']);
      expect(chapters['chapter_01']!.file, 'study/a/chapter_01.json');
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
