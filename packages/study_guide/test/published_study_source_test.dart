import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:study_guide/study_guide.dart';

import 'fixtures.dart';

/// A site serving [files] (paths under [prefix], the beta export's root
/// unless given), counting requests; [offline] fails them all.
class _Site {
  _Site(this.files, {this.prefix = '/data/study-beta/v1/'});

  final Map<String, String> files;
  final String prefix;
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
const _chapterFile = 'study/markel-advanced/chapter_09.json';

/// The beta source's cache key of [path].
String _beta(String path) => 'data/study-beta/v1/$path';

void main() {
  late _Site site;
  late MemoryStudyCache cache;
  PublishedStudySource source({String base = 'https://example.org'}) =>
      PublishedStudySource(
        cache: cache,
        edition: StudyEdition.beta,
        urls: DataUrls(siteBase: base),
        client: site.client,
      );

  setUp(() {
    site = _Site({_index: indexJson(), _chapterFile: chapter09Json()});
    cache = MemoryStudyCache();
  });

  test('a build\'s own study site, else the app\'s normal one', () {
    expect(
      PublishedStudySource.siteUrls('').siteBase,
      const DataUrls().siteBase,
    );
    expect(
      PublishedStudySource.siteUrls('  ').siteBase,
      const DataUrls().siteBase,
    );
    final urls = PublishedStudySource.siteUrls(
      'https://branch.sections.example.org/',
    );
    expect(
      PublishedStudySource.baseOf(urls, StudyEdition.beta).toString(),
      'https://branch.sections.example.org/data/study-beta/v1/',
    );
  });

  test('beside the book\'s /data/v1, under /data/study-beta/v1', () {
    final s = source(base: 'https://preview.example.org/');
    expect(
      PublishedStudySource.baseOf(s.urls, s.edition).toString(),
      'https://preview.example.org/data/study-beta/v1/',
    );
    expect(
      s.resolve(_chapterFile).toString(),
      'https://preview.example.org/data/study-beta/v1/$_chapterFile',
    );
    expect(s.resolve('../v1/catalog.json'), isNull);
    expect(s.resolve('https://elsewhere.org/x.json'), isNull);
  });

  test('fetched and cached when nothing is cached', () async {
    final s = source();
    final idx = await s.index();
    expect(idx!.series.map((s) => s.id), [
      'markel-advanced',
      'walters-original',
    ]);
    expect(cache.read(_beta(_index)), indexJson());
    final guide = await s.chapter(_chapterFile);
    expect(guide!.blocks, hasLength(10));
    expect(cache.read(_beta(_chapterFile)), isNotNull);
    expect(site.requests, hasLength(2));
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
    cache = MemoryStudyCache({_beta(_index): old});
    final s = source();
    expect((await s.index())!.series.single.id, 'old');
    await pumpEventQueue();
    expect(site.requests, hasLength(1));
    expect(cache.read(_beta(_index)), indexJson());
    expect((await s.index())!.series.first.id, 'markel-advanced');
    await pumpEventQueue();
    // Once per run.
    expect(site.requests, hasLength(1));
  });

  test(
    'a refresh that fails or doesn\'t parse keeps the cached copy',
    () async {
      cache = MemoryStudyCache({_beta(_index): indexJson()});
      site.files[_index] = '{"schemaVersion": 2}';
      expect(await source().index(), isNotNull);
      await pumpEventQueue();
      expect(cache.read(_beta(_index)), indexJson());
      site.offline = true;
      expect(await source().index(), isNotNull);
      await pumpEventQueue();
      expect(cache.read(_beta(_index)), indexJson());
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
    expect(cache.read(_beta('study/bad.json')), isNull);
    // A cached copy that no longer parses is fetched again.
    cache = MemoryStudyCache({_beta(_index): 'not json'});
    expect(await source().index(), isNotNull);
  });

  test('the public edition by default: /data/v1/study/, its own cache keys '
      '(never the beta\'s cached files), only the series allowed '
      'publication', () async {
    // A beta build cached the beta export on this device.
    cache = MemoryStudyCache({_beta(_index): indexJson()});
    site = _Site({
      'study/index.json': publicIndexJson(),
      'study/walters-original/chapter_01.json': chapter09Json(),
    }, prefix: '/data/v1/');
    final s = PublishedStudySource(
      cache: cache,
      urls: const DataUrls(siteBase: 'https://example.org'),
      client: site.client,
    );
    expect(s.edition, StudyEdition.public);
    expect(
      s.resolve('study/index.json').toString(),
      'https://example.org/data/v1/study/index.json',
    );
    final idx = await s.index();
    expect(idx!.series.map((s) => s.id), ['walters-original']);
    final file = idx.guidesOf('chapter_01').single.entry.path;
    expect(file, 'study/walters-original/chapter_01.json');
    expect(await s.chapter(file), isNotNull);
    expect(site.requests.map((u) => u.path), [
      '/data/v1/study/index.json',
      '/data/v1/study/walters-original/chapter_01.json',
    ]);
    expect(cache.read('data/v1/study/index.json'), publicIndexJson());
    expect(cache.read(_beta(_index)), indexJson());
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
      _index: indexJson(),
      _chapterFile: chapter09Json(),
      'bad.json': '[]',
    });
    expect(await s.index(), isNotNull);
    expect(await s.chapter(_chapterFile), isNotNull);
    expect(await s.chapter('bad.json'), isNull);
    expect(await s.chapter('none.json'), isNull);
    expect(s.requests, [_index, _chapterFile, 'bad.json', 'none.json']);
  });
}
