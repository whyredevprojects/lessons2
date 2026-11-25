import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' show DataUrls;

import '../model/study_model.dart';
import 'study_cache.dart';
import 'study_source.dart';

/// [StudySource] over the guides the site publishes beside the book, under
/// `/data/v1/study/` on [DataUrls.siteBase]: the index of the series whose
/// teacher allowed publication ([indexPath]), the index of the advanced
/// series ([advancedIndexPath]), and the chapter files both list, all in
/// their public edition and the same v1 shape.
///
/// A cached copy is read first; each file is then refreshed in the
/// background once per run, and the new copy is what the next read gets
/// (the next time a guide is opened), so a guide never changes while it is
/// shown. A file not cached is fetched and cached. A 404, a failed fetch
/// with nothing cached, or a file that doesn't parse reads as absent.
class PublishedStudySource implements StudySource {
  PublishedStudySource({
    required this.cache,
    this.urls = const DataUrls(),
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final StudyCache cache;
  final DataUrls urls;
  final Duration timeout;
  final http.Client _client;

  final _refreshed = <String>{};

  /// The folder on the site the files' paths are relative to.
  static const folder = 'data/v1';

  /// The index of the series whose teacher allowed publication, in [folder].
  static const indexPath = 'study/index.json';

  /// The index of the advanced series, in [folder].
  static const advancedIndexPath = 'study/index-advanced.json';

  /// [folder] on [urls]' site, with a trailing slash.
  static Uri baseOf(DataUrls urls) {
    var site = urls.siteBase;
    while (site.endsWith('/')) {
      site = site.substring(0, site.length - 1);
    }
    return Uri.parse('$site/$folder/');
  }

  /// [path]'s key in [cache]: its path on the site.
  String cacheKey(String path) => '$folder/$path';

  /// [path] (relative to [folder]) on the site; null when it would leave
  /// `study/` (an absolute URL, `..`, the book's files).
  Uri? resolve(String path) {
    final base = baseOf(urls);
    final uri = base.resolve(path);
    final inside =
        uri.scheme == base.scheme &&
        uri.authority == base.authority &&
        uri.path.startsWith('${base.path}study/') &&
        !uri.pathSegments.contains('..');
    return inside ? uri : null;
  }

  @override
  Future<StudyIndex?> index() => read(indexPath, parseStudyIndex);

  @override
  Future<StudyIndex?> advancedIndex() =>
      read(advancedIndexPath, parseStudyIndex);

  @override
  Future<StudyGuide?> chapter(String file) => read(file, parseStudyGuide);

  /// The file at [path], parsed with [parse]: the cached copy (refreshed in
  /// the background), else fetched; null when neither works or it doesn't
  /// parse (a [FormatException]).
  Future<T?> read<T>(String path, T Function(String) parse) async {
    T? tryParse(String? body) {
      if (body == null) return null;
      try {
        return parse(body);
      } on FormatException {
        return null;
      }
    }

    final cached = tryParse(cache.read(cacheKey(path)));
    if (cached != null) {
      _refreshInBackground(path, parse);
      return cached;
    }
    _refreshed.add(path);
    final body = await _fetch(path);
    final fetched = tryParse(body);
    if (fetched != null) await cache.write(cacheKey(path), body!);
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
      await cache.write(cacheKey(path), body);
    }());
  }

  /// The body at [path], or null on 404, other errors, timeout or offline.
  Future<String?> _fetch(String path) async {
    final uri = resolve(path);
    if (uri == null) return null;
    try {
      final res = await _client.get(uri).timeout(timeout);
      if (res.statusCode != 200) return null;
      return utf8.decode(res.bodyBytes);
    } on Object {
      return null;
    }
  }
}
