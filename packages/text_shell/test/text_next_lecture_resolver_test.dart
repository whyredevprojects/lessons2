import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';

ChapterAlignmentsLecture _l(String id, String series) =>
    ChapterAlignmentsLecture(
      id: id,
      url: 'u/$id',
      title: id,
      seriesId: series,
      series: 'S$series',
      part: '',
      durationSeconds: 100,
      alignment: '',
    );

ChapterAlignments _chapter(String key, List<ChapterAlignmentsLecture> ls) =>
    ChapterAlignments(
      chapter: key,
      lectures: ls,
      lines: [
        ChapterAlignmentsLine(
          lineId: '$key-line',
          refs: [
            for (var i = 0; i < ls.length; i++)
              ChapterAlignmentsRef(
                lecture: i,
                startSeconds: 0,
                endSeconds: 5,
                confidence: 1,
              ),
          ],
        ),
      ],
    );

class _Source implements TextSource {
  _Source(this.alignments);

  final Map<String, ChapterAlignments> alignments;

  @override
  Future<List<String>> chapterKeys() async => alignments.keys.toList();

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async =>
      alignments[key];

  @override
  Future<Chapter> chapter(String key) async => const [];

  @override
  Future<Outline?> outline(String lectureId) async => null;

  @override
  Future<Transcript?> transcript(String lectureId) async => null;
}

class _Content implements ContentDataSource {
  @override
  Future<Lecture> getLecture(String id) async => Lecture(
    id: id,
    title: id,
    durationSeconds: 100,
    representations: [
      MediaRepresentation(id: '${id}_audio', url: 'u/$id', type: 'audio/mpeg'),
    ],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Lecture _lecture(String id) =>
    Lecture(id: id, title: id, durationSeconds: 100, representations: const []);

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        textSourceProvider.overrideWithValue(
          _Source({
            // Walters (0): w1, w2 on ch1; w2 also reads into ch2, then w3.
            'chapter_01': _chapter('chapter_01', [
              _l('w1', '0'),
              _l('m1', '37'),
              _l('w2', '0'),
            ]),
            'chapter_02': _chapter('chapter_02', [
              _l('w2', '0'),
              _l('w3', '0'),
            ]),
          }),
        ),
        contentDataSourceProvider.overrideWithValue(_Content()),
        nextLectureResolverProvider.overrideWith(TextNextLectureResolver.new),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<String?> next(String id) async =>
      (await container.read(nextLectureResolverProvider).findNext(_lecture(id)))
          ?.$1
          .id;

  test(
    'the same teacher\'s next class on the chapter, skipping others',
    () async {
      expect(await next('w1'), 'w2');
    },
  );

  test('stops after the teacher\'s last class on the chapter', () async {
    expect(await next('m1'), isNull);
    // Followed in chapter 1, w2 is the last Walters class there.
    container.read(followedChapterProvider.notifier).set('chapter_01');
    expect(await next('w2'), isNull);
  });

  test(
    'a class read across chapters goes on in the followed chapter',
    () async {
      container.read(followedChapterProvider.notifier).set('chapter_02');
      expect(await next('w2'), 'w3');
    },
  );

  test('a class without an alignment stops', () async {
    expect(await next('unaligned'), isNull);
  });
}
