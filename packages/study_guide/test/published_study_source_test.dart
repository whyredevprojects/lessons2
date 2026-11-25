import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

/// A site serving [files] (paths under `/data/v1/`), counting requests;
/// [offline] fails them all.
class _Site {
  _Site(this.files);

  static const prefix = '/data/v1/';

  final Map<String, String> files;
  final requests = <Uri>[];
  bool offline = false;

  late final client = MockClient((req) async {
    requests.add(req.url);
    if (offline) throw http.ClientException('offline');
    final path = req.url.path.startsWith(prefix)
        ? req.url.path.substring(prefix.length)
        : null;
    final body = path == null ? null : files[Uri.decodeComponent(path)];
    return body == null
        ? http.Response('not found', 404)
        : http.Response.bytes(utf8.encode(body), 200);
  });
}

const _index = 'study/index.json';
const _advanced = 'study/index-advanced.json';
const _chapterFile = 'study/markel-advanced/chapter_09.json';

/// The source's cache key of [path].
String _key(String path) => 'data/v1/$path';

void main() {
  late _Site site;
  late MemoryStudyCache cache;
  PublishedStudySource source({String base = 'https://example.org'}) =>
      PublishedStudySource(
        cache: cache,
        urls: DataUrls(siteBase: base),
        client: site.client,
      );

  setUp(() {
    site = _Site({
      _index: publicIndexJson(),
      _advanced: advancedIndexJson(),
      _chapterFile: chapter09Json(),
    });
    cache = MemoryStudyCache();
  });

  test('beside the book, under /data/v1/study', () {
    final s = source(base: 'https://preview.example.org/');
    expect(
      PublishedStudySource.baseOf(s.urls).toString(),
      'https://preview.example.org/data/v1/',
    );
    expect(
      s.resolve(_chapterFile).toString(),
      'https://preview.example.org/data/v1/$_chapterFile',
    );
    expect(s.resolve('catalog.json'), isNull);
    expect(s.resolve('../v1/catalog.json'), isNull);
    expect(s.resolve('https://elsewhere.org/x.json'), isNull);
  });

  test('fetched and cached when nothing is cached', () async {
    final s = source();
    final idx = await s.index();
    expect(idx!.series.map((s) => s.id), ['walters-original']);
    expect(cache.read(_key(_index)), publicIndexJson());
    final advanced = await s.advancedIndex();
    expect(advanced!.series.map((s) => s.id), ['markel-advanced']);
    expect(cache.read(_key(_advanced)), advancedIndexJson());
    final guide = await s.chapter(_chapterFile);
    expect(guide!.blocks, hasLength(10));
    expect(cache.read(_key(_chapterFile)), isNotNull);
    expect(site.requests.map((u) => u.path), [
      '/data/v1/study/index.json',
      '/data/v1/study/index-advanced.json',
      '/data/v1/$_chapterFile',
    ]);
  });

  test('the cached copy first; refreshed in the background once per run, '
      'the new copy read next time', () async {
    final old = jsonEncode({
      'schemaVersion': 1,
      'series': [
        {
          'id': 'old',
          'catalogSeriesId': '1',
          'teacher': 'T',
          'title': 'Old',
          'chapters': <Object>[],
        },
      ],
    });
    cache = MemoryStudyCache({_key(_index): old});
    final s = source();
    expect((await s.index())!.series.single.id, 'old');
    await pumpEventQueue();
    expect(site.requests, hasLength(1));
    expect(cache.read(_key(_index)), publicIndexJson());
    expect((await s.index())!.series.first.id, 'walters-original');
    await pumpEventQueue();
    // Once per run.
    expect(site.requests, hasLength(1));
  });

  test(
    'a refresh that fails or doesn\'t parse keeps the cached copy',
    () async {
      cache = MemoryStudyCache({_key(_index): publicIndexJson()});
      site.files[_index] = '{"schemaVersion": 2}';
      expect(await source().index(), isNotNull);
      await pumpEventQueue();
      expect(cache.read(_key(_index)), publicIndexJson());
      site.offline = true;
      expect(await source().index(), isNotNull);
      await pumpEventQueue();
      expect(cache.read(_key(_index)), publicIndexJson());
    },
  );

  test('offline with nothing cached, a 404, or a file that doesn\'t parse: '
      'absent', () async {
    site.offline = true;
    expect(await source().index(), isNull);
    site.offline = false;
    expect(
      await source().chapter('study/markel-advanced/chapter_20.json'),
      isNull,
    );
    site.files['study/bad.json'] = '{"schemaVersion": 3}';
    expect(await source().chapter('study/bad.json'), isNull);
    expect(cache.read(_key('study/bad.json')), isNull);
    // A cached copy that no longer parses is fetched again.
    cache = MemoryStudyCache({_key(_index): 'not json'});
    expect(await source().index(), isNotNull);
  });

  test('the advanced index not published yet (a 404): absent, nothing '
      'cached, the public index read as ever', () async {
    site.files.remove(_advanced);
    final s = source();
    expect(await s.advancedIndex(), isNull);
    expect(cache.read(_key(_advanced)), isNull);
    expect(await s.index(), isNotNull);
  });

  test('a cached advanced index is kept when the site drops it', () async {
    cache = MemoryStudyCache({_key(_advanced): advancedIndexJson()});
    site.files.remove(_advanced);
    expect(await source().advancedIndex(), isNotNull);
    await pumpEventQueue();
    expect(cache.read(_key(_advanced)), advancedIndexJson());
  });

  test('a slow site times out as absent', () async {
    final hang = Completer<http.Response>();
    final s = PublishedStudySource(
      cache: cache,
      client: MockClient((_) => hang.future),
      timeout: const Duration(milliseconds: 10),
    );
    expect(await s.index(), isNull);
  });

  test('MemoryStudySource reads what it holds', () async {
    final s = MemoryStudySource({
      _index: publicIndexJson(),
      _advanced: advancedIndexJson(),
      _chapterFile: chapter09Json(),
      'bad.json': '[]',
    });
    expect(await s.index(), isNotNull);
    expect(await s.advancedIndex(), isNotNull);
    expect(await s.chapter(_chapterFile), isNotNull);
    expect(await s.chapter('bad.json'), isNull);
    expect(await s.chapter('none.json'), isNull);
    expect(s.requests, [
      _index,
      _advanced,
      _chapterFile,
      'bad.json',
      'none.json',
    ]);
  });
}
