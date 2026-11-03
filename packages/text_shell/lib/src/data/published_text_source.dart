import 'dart:async';
import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'text_source.dart';

/// Keeps network copies of published files between launches, by their path
/// under `/data/v1/`.
abstract interface class TextCache {
  String? read(String path);
  Future<void> write(String path, String body);
}

/// [TextCache] in memory only (tests, web without storage).
class MemoryTextCache implements TextCache {
  final _m = <String, String>{};

  @override
  String? read(String path) => _m[path];

  @override
  Future<void> write(String path, String body) async => _m[path] = body;
}

/// [TextCache] backed by a Hive box. Hive must already be initialised.
class HiveTextCache implements TextCache {
  HiveTextCache._(this._box);

  static const boxName = 'text_cache';

  final Box<String> _box;

  static Future<HiveTextCache> open() async =>
      HiveTextCache._(await Hive.openBox<String>(boxName));

  @override
  String? read(String path) => _box.get(path);

  @override
  Future<void> write(String path, String body) => _box.put(path, body);
}

/// Reads the bundled copy of a published file (path under `/data/v1/`), or
/// null when it is not bundled.
typedef BundledFiles = Future<String?> Function(String path);

/// [TextSource] over the published `/data/v1/` files.
///
/// The text and the chapter alignment indexes are bundled with the app, so
/// the book works offline from the first launch; a network copy cached by an
/// earlier refresh wins over the bundle. Each of those files is refreshed in
/// the background once per run, for the next time it is read. Transcripts
/// and outlines are not bundled: they are fetched when first needed and
/// cached. A missing file (404) or a failed fetch with nothing cached reads
/// as absent; nothing here throws for network reasons.
class PublishedTextSource implements TextSource {
  PublishedTextSource({
    required this.bundled,
    required this.cache,
    this.urls = const DataUrls(),
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final BundledFiles bundled;
  final TextCache cache;
  final DataUrls urls;
  final Duration timeout;
  final http.Client _client;

  final _parsed = <String, Future<Object?>>{};
  final _refreshed = <String>{};

  @override
  Future<List<String>> chapterKeys() async {
    final listing = await _read(
      'chapters/index.json',
      parseIndexListing,
      bundledFirst: true,
    );
    if (listing == null) {
      throw StateError('chapters/index.json is neither bundled nor reachable');
    }
    return [for (final i in listing.items) i.id];
  }

  @override
  Future<Chapter> chapter(String key) async {
    final c = await _read(
      'chapters/${encodePathSegment(key)}.json',
      parseChapter,
      bundledFirst: true,
    );
    if (c == null) throw StateError('No chapter $key');
    return c;
  }

  @override
  Future<ChapterAlignments?> chapterAlignments(String key) => _read(
    'alignments/chapters/${encodePathSegment(key)}.json',
    parseChapterAlignments,
    bundledFirst: true,
  );

  @override
  Future<Transcript?> transcript(String lectureId) => _read(
    'transcripts/${encodePathSegment(lectureId)}.json',
    parseTranscript,
  );

  @override
  Future<Outline?> outline(String lectureId) =>
      _read('outlines/${encodePathSegment(lectureId)}.json', parseOutline);

  /// Parses [path] once per run (memoised), from cache, bundle or network.
  Future<T?> _read<T>(
    String path,
    T Function(String) parse, {
    bool bundledFirst = false,
  }) {
    return (_parsed[path] ??= _load<T>(
      path,
      parse,
      bundledFirst,
    )).then((v) => v as T?);
  }

  Future<T?> _load<T>(
    String path,
    T Function(String) parse,
    bool bundledFirst,
  ) async {
    T? tryParse(String? body) {
      if (body == null) return null;
      try {
        return parse(body);
      } on FormatException {
        return null;
      }
    }

    final cached = tryParse(cache.read(path));
    if (bundledFirst) {
      final value = cached ?? tryParse(await bundled(path));
      if (value != null) {
        _refreshInBackground<T>(path, parse);
        return value;
      }
    } else if (cached != null) {
      return cached;
    }
    final body = await _fetch(path);
    final fetched = tryParse(body);
    if (fetched != null) await cache.write(path, body!);
    return fetched;
  }

  void _refreshInBackground<T>(String path, T Function(String) parse) {
    if (!_refreshed.add(path)) return;
    unawaited(() async {
      final body = await _fetch(path);
      if (body == null) return;
      try {
        parse(body);
      } on FormatException {
        return;
      }
      await cache.write(path, body);
    }());
  }

  /// The body at [path], or null on 404, other errors, timeout or offline.
  Future<String?> _fetch(String path) async {
    try {
      final res = await _client.get(urls.resolve(path)).timeout(timeout);
      if (res.statusCode != 200) return null;
      return utf8.decode(res.bodyBytes);
    } on Object {
      return null;
    }
  }
}
