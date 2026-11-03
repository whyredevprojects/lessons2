import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:text_shell/text_shell.dart';

Lecture _lecture(String id) => Lecture(
  id: id,
  title: id,
  durationSeconds: 600,
  representations: [
    MediaRepresentation(id: '${id}_r', url: 'u/$id', type: 'audio/mpeg'),
  ],
);

class _Playback extends PlaybackNotifier {
  _Playback(this.initial);
  final PlaybackState initial;
  final loads = <(String, Duration?)>[];
  final seeks = <Duration>[];

  @override
  PlaybackState build() => initial;

  @override
  Future<void> load(
    Lecture lecture,
    MediaRepresentation media, {
    String? seriesId,
    bool forcePlay = false,
    Duration? startAt,
    bool startPlaying = true,
  }) async {
    loads.add((lecture.id, startAt));
    state = state.copyWith(currentLecture: lecture, isPlaying: true);
  }

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    state = state.copyWith(position: position);
  }

  @override
  Future<void> play() async => state = state.copyWith(isPlaying: true);
}

class _Content implements ContentDataSource {
  @override
  Future<Lecture> getLecture(String id) async => _lecture(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ChapterAlignmentsLecture _l(String id) => ChapterAlignmentsLecture(
  id: id,
  url: 'u/$id',
  title: id,
  seriesId: '0',
  series: 'S0',
  part: '',
  durationSeconds: 600,
  alignment: '',
);

ChapterAlignmentsRef _r(int lecture, double start) => ChapterAlignmentsRef(
  lecture: lecture,
  startSeconds: start,
  endSeconds: start + 5,
  confidence: 1,
);

class _Source implements TextSource {
  final _data = {
    'chapter_01': ChapterAlignments(
      chapter: 'chapter_01',
      lectures: [_l('a')],
      lines: [
        ChapterAlignmentsLine(lineId: 'x1', refs: [_r(0, 10)]),
        ChapterAlignmentsLine(lineId: 'x2', refs: [_r(0, 100)]),
      ],
    ),
    'chapter_02': ChapterAlignments(
      chapter: 'chapter_02',
      lectures: [_l('a'), _l('b')],
      lines: [
        ChapterAlignmentsLine(lineId: 'y1', refs: [_r(0, 400), _r(1, 5)]),
      ],
    ),
  };

  @override
  Future<List<String>> chapterKeys() async => _data.keys.toList();

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async => _data[key];

  @override
  Future<Chapter> chapter(String key) async => const [];
}

ProviderContainer _container(_Playback playback) {
  final c = ProviderContainer(
    overrides: [
      ...textShellOverrides(source: _Source(), title: 'T'),
      contentDataSourceProvider.overrideWithValue(_Content()),
      playbackProvider.overrideWith(() => playback),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('playLecture', () {
    test('a loaded class seeks', () async {
      final p = _Playback(PlaybackState(currentLecture: _lecture('a')));
      final c = _container(p);
      await c
          .read(textPlaybackProvider)
          .playLecture('chapter_01', 'a', const Duration(seconds: 7));
      expect(p.seeks, [const Duration(seconds: 7)]);
      expect(p.loads, isEmpty);
    });

    test('a class still loading is loaded again at the new start', () async {
      final p = _Playback(
        PlaybackState(currentLecture: _lecture('a'), isLoading: true),
      );
      final c = _container(p);
      await c
          .read(textPlaybackProvider)
          .playLecture('chapter_01', 'a', const Duration(seconds: 7));
      expect(p.loads, [('a', const Duration(seconds: 7))]);
      expect(p.seeks, isEmpty);
    });

    test('a class whose load failed is loaded again', () async {
      final p = _Playback(
        PlaybackState(currentLecture: _lecture('a'), error: 'Playback failed.'),
      );
      final c = _container(p);
      await c
          .read(textPlaybackProvider)
          .playLecture('chapter_01', 'a', Duration.zero);
      expect(p.loads, [('a', Duration.zero)]);
    });
  });

  group('where the playing class is', () {
    test('the followed chapter and the current line', () async {
      final p = _Playback(
        PlaybackState(
          currentLecture: _lecture('a'),
          position: const Duration(seconds: 102),
        ),
      );
      final c = _container(p);
      c.read(followedChapterProvider.notifier).set('chapter_01');
      await c.read(lectureChaptersProvider.future);
      expect(c.read(playingChapterProvider), 'chapter_01');
      expect(
        await c.read(textPlaybackProvider).placeOfPlaying(),
        const ReadingPlace('chapter_01', 'x2'),
      );
    });

    test('in a gap: the last line reached', () async {
      final p = _Playback(
        PlaybackState(
          currentLecture: _lecture('a'),
          position: const Duration(seconds: 80),
        ),
      );
      final c = _container(p);
      c.read(followedChapterProvider.notifier).set('chapter_01');
      expect(
        await c.read(textPlaybackProvider).placeOfPlaying(),
        const ReadingPlace('chapter_01', 'x1'),
      );
    });

    test('a followed chapter the class does not read is ignored', () async {
      final p = _Playback(PlaybackState(currentLecture: _lecture('b')));
      final c = _container(p);
      c.read(followedChapterProvider.notifier).set('chapter_01');
      await c.read(lectureChaptersProvider.future);
      expect(c.read(playingChapterProvider), 'chapter_02');
      expect(
        (await c.read(textPlaybackProvider).placeOfPlaying())?.chapterKey,
        'chapter_02',
      );
    });
  });

  test('a file missing while offline is found once back online', () async {
    var online = false;
    final s = PublishedTextSource(
      bundled: (_) async => null,
      cache: MemoryTextCache(),
      client: MockClient((req) async {
        if (!online) throw Exception('offline');
        return http.Response(
          '{"schemaVersion":1,"chapter":"chapter_03","lectures":[],"lines":[]}',
          200,
        );
      }),
    );
    expect(await s.chapterAlignments('chapter_03'), isNull);
    online = true;
    expect((await s.chapterAlignments('chapter_03'))?.chapter, 'chapter_03');
  });

  test(
    'a new bundled snapshot drops copies cached under the old one',
    () async {
      final dir = Directory.systemTemp.createTempSync('text_cache_test');
      addTearDown(() => dir.deleteSync(recursive: true));
      Hive.init(dir.path);
      addTearDown(Hive.close);

      var cache = await HiveTextCache.open(snapshot: 'v1');
      await cache.write('chapters/chapter_01.json', 'old');
      await Hive.close();

      cache = await HiveTextCache.open(snapshot: 'v1');
      expect(cache.read('chapters/chapter_01.json'), 'old');
      await Hive.close();

      cache = await HiveTextCache.open(snapshot: 'v2');
      expect(cache.read('chapters/chapter_01.json'), isNull);
    },
  );
}
