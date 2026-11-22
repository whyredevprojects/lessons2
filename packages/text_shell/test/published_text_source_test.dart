import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:text_shell/text_shell.dart';

const _chapter = '[{"label":"א","children":[{"id":"l1","text":"שורה"}]}]';
const _index =
    '{"schemaVersion":1,"items":[{"id":"chapter_01","path":"chapters/chapter_01.json","schema":"schema/chapter.schema.json"}]}';
const _alignments =
    '{"schemaVersion":1,"chapter":"chapter_02","lectures":[],"lines":[]}';

void main() {
  late Map<String, String> bundle;
  late MemoryTextCache cache;
  late List<String> fetched;

  PublishedTextSource source(Map<String, http.Response> net) {
    return PublishedTextSource(
      bundled: (p) async => bundle[p],
      cache: cache,
      client: MockClient((req) async {
        fetched.add(req.url.path);
        return net[req.url.path] ?? http.Response('', 404);
      }),
    );
  }

  setUp(() {
    bundle = {
      'chapters/index.json': _index,
      'chapters/chapter_01.json': _chapter,
    };
    cache = MemoryTextCache();
    fetched = [];
  });

  test('chapters come from the bundle, then refresh into the cache', () async {
    const fresh = '[{"children":[{"id":"l1","text":"חדש"}]}]';
    final s = source({
      '/data/v1/chapters/chapter_01.json': http.Response.bytes(
        utf8.encode(fresh),
        200,
      ),
    });
    expect(await s.chapterKeys(), ['chapter_01']);
    final c = await s.chapter('chapter_01');
    expect(c.single.label, 'א');
    await pumpEventQueue();
    expect(cache.read('chapters/chapter_01.json'), fresh);
    // Next run: the cached network copy wins over the bundle.
    final next = await source({}).chapter('chapter_01');
    expect(next.single.label, isNull);
  });

  test('an invalid network copy never replaces the bundle', () async {
    final s = source({
      '/data/v1/chapters/chapter_01.json': http.Response('{"oops":1}', 200),
    });
    await s.chapter('chapter_01');
    await pumpEventQueue();
    expect(cache.read('chapters/chapter_01.json'), isNull);
  });

  test(
    'a file not bundled is fetched once, cached, and absent on 404',
    () async {
      final s = source({
        '/data/v1/alignments/chapters/chapter_02.json': http.Response(
          _alignments,
          200,
        ),
      });
      expect((await s.chapterAlignments('chapter_02'))!.chapter, 'chapter_02');
      expect((await s.chapterAlignments('chapter_02'))!.lines, isEmpty);
      expect(fetched.where((p) => p.contains('chapter_02')).length, 1);
      expect(cache.read('alignments/chapters/chapter_02.json'), _alignments);
      expect(await s.chapterAlignments('chapter_99'), isNull);
    },
  );

  test('a chapter the alignment listing leaves out is never fetched', () async {
    bundle['alignments/chapters/index.json'] = '{"schemaVersion":1,"items":[{"id":"chapter_02","path":"alignments/chapters/chapter_02.json","schema":"x"}]}';
    final s = source({});
    expect(await s.chapterAlignments('chapter_51'), isNull);
    expect(fetched.where((p) => p.contains('chapter_51')), isEmpty);
  });

  test('outlines: only listed classes are requested', () async {
    const outline =
        '{"schemaVersion":1,"lectureId":"a.mp3","generatedBy":"x","topics":[{"title":"T","startSeconds":1.5,"confidence":"HIGH"}]}';
    final s = source({
      '/data/v1/outlines/index.json': http.Response(
        '{"schemaVersion":1,"items":[{"id":"a.mp3","path":"outlines/a.mp3.json","schema":"x"}]}',
        200,
      ),
      '/data/v1/outlines/a.mp3.json': http.Response(outline, 200),
    });
    expect((await s.outline('a.mp3'))!.topics.single.title, 'T');
    expect(await s.outline('b.mp3'), isNull);
    expect(fetched.where((p) => p.contains('b.mp3')), isEmpty);
  });

  test('offline with nothing cached reads as absent', () async {
    final s = PublishedTextSource(
      bundled: (_) async => null,
      cache: cache,
      client: MockClient((_) => throw Exception('offline')),
    );
    expect(await s.chapterAlignments('chapter_01'), isNull);
    expect(s.chapter('chapter_01'), throwsStateError);
  });

  test('an extension reads its own published file: fetched, cached, parsed '
      'once; absent files are asked for again', () async {
    var parsed = 0;
    String parse(String body) {
      parsed++;
      return (jsonDecode(body) as Map)['guide'] as String;
    }

    final s = source({
      '/data/v1/study/s1/chapter_01.json': http.Response('{"guide":"g"}', 200),
    });
    expect(await s.read('study/s1/chapter_01.json', parse), 'g');
    expect(await s.read('study/s1/chapter_01.json', parse), 'g');
    expect(parsed, 1);
    expect(cache.read('study/s1/chapter_01.json'), '{"guide":"g"}');

    expect(await s.read('study/s1/chapter_02.json', parse), isNull);
    expect(await s.read('study/s1/chapter_02.json', parse), isNull);
    expect(
      fetched.where((p) => p.endsWith('study/s1/chapter_02.json')),
      hasLength(2),
    );
  });
}
