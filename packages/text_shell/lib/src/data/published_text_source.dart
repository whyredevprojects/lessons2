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

  static const _snapshotKey = '#snapshot';

  /// Opens the cache for the app's bundled data [snapshot] (an id that
  /// changes whenever the bundled files are refreshed). Copies cached under
  /// another snapshot are dropped: they may be older than the new bundle,
  /// and a cached copy always wins over the bundle.
  static Future<HiveTextCache> open({String? snapshot}) async {
    final box = await Hive.openBox<String>(boxName);
    if (snapshot != null && box.get(_snapshotKey) != snapshot) {
      await box.clear();
      await box.put(_snapshotKey, snapshot);
    }
    return HiveTextCache._(box);
  }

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
/// earlier refresh wins over the bundle. Each file is refreshed in the
/// background once per run, for the next time it is read. A file that is
/// neither cached nor bundled is fetched and cached. A missing file (404) or
/// a failed fetch with nothing cached reads as absent; nothing here throws
/// for network reasons.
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
    final listing = await read('chapters/index.json', parseIndexListing);
    if (listing == null) {
      throw StateError('chapters/index.json is neither bundled nor reachable');
    }
    return [for (final i in listing.items) i.id];
  }

  @override
  Future<Chapter> chapter(String key) async {
    final c = await read(
      'chapters/${encodePathSegment(key)}.json',
      parseChapter,
    );
    if (c == null) throw StateError('No chapter $key');
    return c;
  }

  /// Null without a request for a chapter the published listing leaves out
  /// (no class is aligned to it), so those chapters never hit the network.
  @override
  Future<ChapterAlignments?> chapterAlignments(String key) async {
    final listing = await read(
      'alignments/chapters/index.json',
      parseIndexListing,
    );
    if (listing != null && !listing.items.any((i) => i.id == key)) {
      return null;
    }
    return read(
      'alignments/chapters/${encodePathSegment(key)}.json',
      parseChapterAlignments,
    );
  }

  /// A class's published topic outline, or null when none is published.
  /// Not part of [TextSource] (topics belong to the player, not the text);
  /// an app adapts it to app_core's `LectureTopicsSource`. Only classes in
  /// the published listing are requested.
  Future<Outline?> outline(String lectureId) async {
    final listing = await read('outlines/index.json', parseIndexListing);
    if (listing != null && !listing.items.any((i) => i.id == lectureId)) {
      return null;
    }
    return read('outlines/${encodePathSegment(lectureId)}.json', parseOutline);
  }

  /// The published file at [path] (under `/data/v1/`), parsed with [parse]
  /// once per run, from cache, bundle or network, with the same refresh
  /// and offline rules as the book's own files; null when it is neither
  /// cached, bundled nor reachable, or [parse] throws a [FormatException].
  ///
  /// For an extension's own published files (a study guide, a commentary):
  /// it adapts this to its own data source rather than this class growing
  /// a method per kind of file. Only found files are memoised: an absent one
  /// (offline, 404) is asked for again next time, so going online later
  /// still finds it.
  Future<T?> read<T>(String path, T Function(String) parse) async {
    final value = await (_parsed[path] ??= _load<T>(path, parse));
    if (value == null) _parsed.remove(path);
    return value as T?;
  }

  Future<T?> _load<T>(String path, T Function(String) parse) async {
    T? tryParse(String? body) {
      if (body == null) return null;
      try {
        return parse(body);
      } on FormatException {
        return null;
      }
    }

    final value = tryParse(cache.read(path)) ?? tryParse(await bundled(path));
    if (value != null) {
      _refreshInBackground<T>(path, parse);
      return value;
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
