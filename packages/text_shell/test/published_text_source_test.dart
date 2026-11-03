import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:text_shell/text_shell.dart';

const _chapter = '[{"label":"א","children":[{"id":"l1","text":"שורה"}]}]';
const _index =
    '{"schemaVersion":1,"items":[{"id":"chapter_01","path":"chapters/chapter_01.json","schema":"schema/chapter.schema.json"}]}';
const _transcript =
    '{"schemaVersion":1,"lectureId":"a b.mp3","language":"he","segments":[{"startSeconds":0,"endSeconds":4,"text":"x"}]}';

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

  test('transcripts are fetched once, cached, and absent on 404', () async {
    final s = source({
      '/data/v1/transcripts/a%20b.mp3.json': http.Response.bytes(
        utf8.encode(_transcript),
        200,
      ),
    });
    expect((await s.transcript('a b.mp3'))!.segments.single.text, 'x');
    expect((await s.transcript('a b.mp3'))!.lectureId, 'a b.mp3');
    expect(fetched.where((p) => p.contains('transcripts')).length, 1);
    expect(cache.read('transcripts/a%20b.mp3.json'), _transcript);
    expect(await s.transcript('missing.mp3'), isNull);
    expect(await s.chapterAlignments('chapter_99'), isNull);
  });

  test('offline with nothing cached reads as absent', () async {
    final s = PublishedTextSource(
      bundled: (_) async => null,
      cache: cache,
      client: MockClient((_) => throw Exception('offline')),
    );
    expect(await s.outline('x.mp3'), isNull);
    expect(s.chapter('chapter_01'), throwsStateError);
  });
}
