import 'dart:async';
import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';
import 'package:http/http.dart' as http;
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import 'shaar_hayichud_content.dart';

/// Where the live catalog is published.
final Uri liveCatalogUrl = const DataUrls().catalog;

/// Persists the last good network copy of `catalog.json` between launches.
abstract interface class CatalogCache {
  String? read();
  Future<void> write(String body);
}

/// [CatalogCache] backed by a Hive box. Hive must already be initialised
/// (bootstrap does this via `LocalUserStateDataSource.init`).
class HiveCatalogCache implements CatalogCache {
  HiveCatalogCache._(this._box);

  static const _boxName = 'catalog_cache';
  static const _key = 'catalog.json';

  final Box<String> _box;

  static Future<HiveCatalogCache> open() async =>
      HiveCatalogCache._(await Hive.openBox<String>(_boxName));

  @override
  String? read() => _box.get(_key);

  @override
  Future<void> write(String body) => _box.put(_key, body);
}

/// Loads the content tree without touching the network, then refreshes the
/// cached catalog in the background for the next launch.
///
/// Startup order: last cached network copy if it is a valid catalog, else the
/// bundled `assets/catalog.json` snapshot. [refresh] never throws: a 404
/// (before the endpoint is live), offline, timeout or invalid body simply
/// leaves the cache as it was.
class CatalogLoader {
  CatalogLoader({
    required this.bundled,
    required this.cache,
    http.Client? client,
    Uri? url,
    this.timeout = const Duration(seconds: 15),
  }) : _client = client,
       url = url ?? liveCatalogUrl;

  /// The bundled snapshot's JSON text. Must be a valid catalog.
  final String bundled;
  final CatalogCache cache;
  final Uri url;
  final Duration timeout;
  final http.Client? _client;

  /// Builds content from the cached network copy, falling back to the
  /// bundled snapshot when there is no cache or it cannot be used.
  ShaarHayichudContent load() {
    final cached = cache.read();
    if (cached != null) {
      final content = _tryBuild(cached);
      if (content != null) return content;
    }
    return ShaarHayichudContent.fromCatalog(parseCatalog(bundled));
  }

  /// Fetches the live catalog and caches it if it is valid. Returns whether
  /// the cache was updated.
  Future<bool> refresh() async {
    final client = _client ?? http.Client();
    try {
      final response = await client.get(url).timeout(timeout);
      if (response.statusCode != 200) return false;
      // Decode as UTF-8 regardless of the Content-Type charset.
      final body = utf8.decode(response.bodyBytes);
      if (_tryBuild(body) == null) return false;
      if (body == cache.read()) return false;
      await cache.write(body);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (_client == null) client.close();
    }
  }

  static ShaarHayichudContent? _tryBuild(String body) {
    try {
      return ShaarHayichudContent.fromCatalog(parseCatalog(body));
    } catch (_) {
      // Anything unusable (bad JSON, schema mismatch, structure the app can't
      // map) means "don't use this copy"; never fail startup over it.
      return null;
    }
  }
}
