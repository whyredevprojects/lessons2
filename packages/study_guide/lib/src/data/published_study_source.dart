import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' show DataUrls;

import '../model/study_chapter.dart';
import '../model/study_index.dart';
import 'study_cache.dart';
import 'study_source.dart';

/// Which of the site's two exports of the study guides to read.
///
/// The sections repo publishes the guides twice: [public], the series
/// whose teacher allowed publication, in their public edition (sensitive
/// blocks replaced or dropped), versioned beside the book under
/// `/data/v1/study/`; and the beta export, every series as written, unlisted
/// under `/data/study-beta/`. Every build reads [public]; only the closed
/// beta and branch previews may read the beta export, which an app names
/// with `StudyEdition.beta` behind `if (studyBetaEnabled)` (feature_flags),
/// so the compiler drops it, folder name and all, from every other build.
final class StudyEdition {
  const StudyEdition._(this.folder, this.indexPath);

  /// The public edition: `/data/v1/study/`.
  static const public = StudyEdition._('data/v1', 'study/index.json');

  /// The beta export: `/data/study-beta/`. Closed beta and previews only.
  static const beta = StudyEdition._('data/study-beta', 'index.json');

  /// The folder on the site its files' paths are relative to.
  final String folder;

  /// Its index's path in [folder].
  final String indexPath;
}

/// [StudySource] over the guides the site publishes, in one
/// [StudyEdition], beside the book's `/data/v1/` ([DataUrls.siteBase]).
///
/// A cached copy is read first; each file is then refreshed in the
/// background once per run, and the new copy is what the next read gets
/// (the next time a guide is opened), so a guide never changes while it is
/// shown. A file not cached is fetched and cached. A 404, a failed fetch
/// with nothing cached, or a file that doesn't parse reads as absent.
class PublishedStudySource implements StudySource {
  PublishedStudySource({
    required this.cache,
    this.edition = StudyEdition.public,
    this.urls = const DataUrls(),
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client ?? http.Client();

  final StudyCache cache;

  /// Which export it reads. Its paths (the cache's keys) differ between
  /// the two, so neither ever reads the other's cached files.
  final StudyEdition edition;
  final DataUrls urls;
  final Duration timeout;
  final http.Client _client;

  final _refreshed = <String>{};

  /// The site to read the guides from: [site] (a build's `studyDataBase`,
  /// e.g. a sections branch preview that publishes the export before the
  /// site does), or the app's normal site when it is empty.
  static DataUrls siteUrls(String site) {
    final trimmed = site.trim();
    return trimmed.isEmpty ? const DataUrls() : DataUrls(siteBase: trimmed);
  }

  /// [edition]'s folder on [urls]' site, with a trailing slash.
  static Uri baseOf(DataUrls urls, StudyEdition edition) {
    var site = urls.siteBase;
    while (site.endsWith('/')) {
      site = site.substring(0, site.length - 1);
    }
    return Uri.parse('$site/${edition.folder}/');
  }

  /// [path] (relative to the folder) on the site; null when it would leave
  /// the folder (an absolute URL, `..`).
  Uri? resolve(String path) {
    final base = baseOf(urls, edition);
    final uri = base.resolve(path);
    final inside =
        uri.scheme == base.scheme &&
        uri.authority == base.authority &&
        uri.path.startsWith(base.path) &&
        !uri.pathSegments.contains('..');
    return inside ? uri : null;
  }

  @override
  Future<StudyIndex?> index() => read(edition.indexPath, StudyIndex.parse);

  @override
  Future<StudyChapter?> chapter(String file) => read(file, StudyChapter.parse);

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

    final cached = tryParse(cache.read(path));
    if (cached != null) {
      _refreshInBackground(path, parse);
      return cached;
    }
    _refreshed.add(path);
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
