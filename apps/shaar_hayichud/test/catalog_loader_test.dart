import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'bundled_snapshot.dart';

class _MemoryCache implements CatalogCache {
  _MemoryCache([this.body]);
  String? body;
  int writes = 0;

  @override
  String? read() => body;

  @override
  Future<void> write(String body) async {
    this.body = body;
    writes++;
  }
}

void main() {
  final bundled = readBundledSnapshot('catalog.json');
  // Expectations come from the bundled catalog itself, so a new snapshot
  // with more (or reordered) series doesn't break them.
  final bundledSeries = parseCatalog(bundled).series;
  final hiddenIds = {
    for (final s in (jsonDecode(bundled) as Map)['series'] as List)
      if ((s as Map)['hidden'] == true) s['id'] as String,
  };
  final bundledTopIds = [
    for (final s in bundledSeries)
      if (!hiddenIds.contains(s.id)) 'top_${s.id}',
  ];
  // A valid catalog that differs from the bundled one: drop the last series.
  final live = () {
    final json = jsonDecode(bundled) as Map<String, dynamic>;
    (json['series'] as List).removeLast();
    return jsonEncode(json);
  }();

  CatalogLoader loader(_MemoryCache cache, http.Client client) =>
      CatalogLoader(bundled: bundled, cache: cache, client: client);

  test('live fixture is a valid, smaller catalog', () {
    expect(bundledSeries.length, greaterThan(1));
    expect(live, isNot(bundled));
    final cache = _MemoryCache(live);
    expect(
      loader(
        cache,
        MockClient((_) async => http.Response('', 500)),
      ).load().topLevelItems.map((t) => t.id),
      bundledTopIds.sublist(0, bundledTopIds.length - 1),
    );
  });

  test('load uses the bundled snapshot when nothing is cached', () {
    final content = loader(
      _MemoryCache(),
      MockClient((_) async => http.Response('', 500)),
    ).load();
    expect(content.topLevelItems.map((t) => t.id), bundledTopIds);
  });

  test('extra series are listed after the others', () {
    final extra = bundledSeries.map((s) => s.isExtra).toList();
    expect(extra, contains(true));
    expect(extra.skipWhile((e) => !e), everyElement(isTrue));
  });

  test(
    'a hidden series is not listed, but what was saved from it opens',
    () async {
      expect(hiddenIds, isNotEmpty);
      final content = ShaarHayichudContent.parse(bundled);
      final ds = ShaarHayichudContentDataSource(content);
      for (final s in bundledSeries.where((s) => hiddenIds.contains(s.id))) {
        expect(
          content.topLevelItems.map((t) => t.id),
          isNot(contains('top_${s.id}')),
        );
        expect((await ds.getNavigationTag(s.id)).extra, isTrue);
        expect(
          (await ds.getLecture(s.allLectures.first.id)).representations,
          isNotEmpty,
        );
      }
    },
  );

  test('load ignores an invalid cached copy', () {
    final content = loader(
      _MemoryCache('<html>not json</html>'),
      MockClient((_) async => http.Response('', 500)),
    ).load();
    expect(content.topLevelItems.map((t) => t.id), bundledTopIds);
  });

  test('refresh caches a valid 200 response from the live URL', () async {
    final cache = _MemoryCache();
    Uri? requested;
    final ok = await loader(
      cache,
      MockClient((req) async {
        requested = req.url;
        return http.Response.bytes(utf8.encode(live), 200);
      }),
    ).refresh();
    expect(ok, isTrue);
    expect(
      requested.toString(),
      'https://www.shaarhayichudresources.com/data/v1/catalog.json',
    );
    expect(cache.body, live);
  });

  test(
    'refresh leaves the cache alone on 404, bad body, error, timeout',
    () async {
      final responses = <Future<http.Response> Function()>[
        () async => http.Response('Not found', 404),
        () async => http.Response('{"schemaVersion":2}', 200),
        () async => throw const SocketException('offline'),
        () => Completer<http.Response>().future,
      ];
      for (final respond in responses) {
        final cache = _MemoryCache(live);
        final ok = await CatalogLoader(
          bundled: bundled,
          cache: cache,
          client: MockClient((_) => respond()),
          timeout: const Duration(milliseconds: 50),
        ).refresh();
        expect(ok, isFalse);
        expect(cache.body, live);
        expect(cache.writes, 0);
      }
    },
  );

  test('refresh decodes the body as UTF-8 without a charset', () async {
    final hebrew = live.replaceFirst(
      '"title":${jsonEncode(bundledSeries.first.title)}',
      '"title":"שער היחוד"',
    );
    expect(hebrew, isNot(live));
    final cache = _MemoryCache();
    final ok = await loader(
      cache,
      MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(hebrew),
          200,
          headers: {'content-type': 'application/json'},
        ),
      ),
    ).refresh();
    expect(ok, isTrue);
    expect(
      loader(
        cache,
        MockClient((_) async => http.Response('', 500)),
      ).load().navTags[bundledSeries.first.id]!.title,
      contains('שער היחוד'),
    );
  });

  test('refresh skips the write when the body is unchanged', () async {
    final cache = _MemoryCache(live);
    final ok = await loader(
      cache,
      MockClient((_) async => http.Response.bytes(utf8.encode(live), 200)),
    ).refresh();
    expect(ok, isFalse);
    expect(cache.writes, 0);
  });
}
