import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'build.dart';
import 'data_store.dart';

/// Why a download isn't going on.
enum DataTrouble {
  /// No connection, or none that reaches the server.
  offline,

  /// The server answers, but not with the data.
  server,

  /// The device is full.
  noRoom,

  /// The server no longer has data that this version of the app can read.
  oldApp,
}

/// How far the download is of what the app has yet to get: before it opens,
/// the files it opens with; after, the rest.
@immutable
class DataProgress {
  const DataProgress({this.done = 0, this.total = 0, this.trouble});

  /// Bytes.
  final int done;

  /// Bytes; 0 while it isn't known, and when there is nothing left to get.
  final int total;

  /// Null while all is well. It tries again by itself.
  final DataTrouble? trouble;

  double? get part => total == 0 ? null : done / total;
}

/// The app's data: on the device, and downloaded when it isn't.
///
/// The app opens with one build and stays with it until it is closed, since
/// the files of two builds don't fit together. A newer build is downloaded
/// meanwhile, what differs of it, and is the one opened with next time.
class AppData<T> {
  AppData(
    this.source, {
    required this._store,
    http.Client? client,
    this._connected = _whenConnected,
    this._pause = _backoff,
  }) : _http = client ?? http.Client();

  final DataSource<T> source;

  /// Null where the browser does the keeping.
  final DataStore? _store;
  final http.Client _http;

  /// Says when there is a connection again.
  final Stream<void> Function() _connected;
  final Duration Function(int failures) _pause;

  final _progress = ValueNotifier(const DataProgress());
  ValueListenable<DataProgress> get progress => _progress;

  DataBuild? _build;
  var _failures = 0;
  Completer<void>? _waiting;

  /// Whether what is being downloaded is nothing that anyone misses.
  var _quiet = false;

  static const _wait = Duration(seconds: 30);
  static const _atOnce = 6;

  static Duration _backoff(int failures) =>
      Duration(seconds: math.min(60, 2 << math.min(failures, 5)));

  /// Only a change counts: a device tells its state to whoever begins to
  /// listen, and a server that doesn't answer would be asked without a pause.
  static Stream<void> _whenConnected() async* {
    bool any(List<ConnectivityResult> now) =>
        now.any((c) => c != ConnectivityResult.none);
    var was = any(await Connectivity().checkConnectivity());
    await for (final now in Connectivity().onConnectivityChanged) {
      if (any(now) && !was) yield null;
      was = any(now);
    }
  }

  /// What the app opens with, from the device; null when it has to be
  /// downloaded first ([download]).
  Future<T?> open() async {
    final store = _store;
    if (store == null) return null;
    for (final slot in [DataSlot.next, DataSlot.current]) {
      final text = await store.manifest(slot);
      if (text == null) continue;
      try {
        final build = source.parse(text);
        final content = await source.read((path) async {
          final bytes = await store.read(build.files[path]!.sha256);
          return bytes ?? (throw StateError('$path is gone'));
        });
        if (slot == DataSlot.next) {
          await store.setManifest(DataSlot.current, text);
          await store.setManifest(DataSlot.next, null);
        }
        _build = build;
        await store
            .keepOnly({for (final f in build.files.values) f.sha256})
            .catchError((Object e) => debugPrint('Old data stays: $e'));
        return content;
      } on Object catch (e) {
        // Left by another version of the app, or damaged: get it again. What
        // is whole of it stays, and isn't downloaded twice.
        debugPrint('The data (${slot.name}) does not open: $e');
        await _dropDamaged(text);
      }
    }
    return null;
  }

  /// Has the files that the app opens with downloaded again if they are not
  /// what was written.
  Future<void> _dropDamaged(String manifest) async {
    try {
      final build = source.parse(manifest);
      for (final path in source.first) {
        final hash = build.files[path]!.sha256;
        final bytes = await _store!.read(hash);
        if (bytes != null && sha256.convert(bytes).toString() != hash) {
          await _store.delete(hash);
        }
      }
    } on Object catch (e) {
      debugPrint('The damaged data was not looked through: $e');
    }
  }

  /// Gets what the app opens with, however long it takes to have a
  /// connection.
  Future<T> download() => _untilDone(() async {
    final text = await _manifest();
    final build = source.parse(text);
    await _get(build, source.first);
    final content = await source.read((path) => _load(build, path));
    await _store?.setManifest(DataSlot.current, text);
    _build = build;
    _progress.value = const DataProgress();
    return content;
  });

  /// Gets the rest of the data, then a newer build if there is one. To be
  /// started once the app is open; it is done when all is on the device.
  Future<void> keepUpToDate() async {
    final store = _store;
    final build = _build;
    if (store == null || build == null) return;
    await _untilDone(() async {
      // Before the rest of this build, which the server may not have any more.
      final missing = await _missing(build, build.files.keys);
      _quiet = missing.isEmpty;
      String? text;
      try {
        text = await _manifest();
      } on Object {
        // With all of this build here, a newer one can wait for another day.
        if (missing.isEmpty) return;
        rethrow;
      }
      final newest = source.parse(text);
      if (newest.id == build.id) {
        await _get(build, build.files.keys);
      } else {
        await _get(newest, source.first);
        await source.read((path) => _load(newest, path));
        // What opens is better than what is only partly here.
        if (missing.isNotEmpty) await store.setManifest(DataSlot.next, text);
        await _get(newest, newest.files.keys);
        await store.setManifest(DataSlot.next, text);
      }
    });
    _progress.value = const DataProgress();
  }

  /// A file of the build that the app opened with, from the device if it is
  /// there.
  Future<Uint8List> load(String path) => _load(_build!, path);

  /// Tries again now, not in a while.
  void retry() {
    if (_waiting case final waiting? when !waiting.isCompleted) {
      waiting.complete();
    }
  }

  Future<Uint8List> _load(DataBuild build, String path) async {
    final file = build.files[path];
    if (file == null) throw StateError('No file $path in the data');
    return await _store?.read(file.sha256) ??
        _held.remove(file.sha256) ??
        await _fetch(file);
  }

  Future<R> _untilDone<R>(Future<R> Function() work) async {
    _failures = 0;
    while (true) {
      try {
        return await work();
      } on Object catch (e) {
        final trouble = switch (e) {
          NoRoomException() => DataTrouble.noRoom,
          _Gone() => DataTrouble.oldApp,
          http.ClientException() || TimeoutException() => DataTrouble.offline,
          _ => DataTrouble.server,
        };
        debugPrint('The data did not download: $e');
        final now = _progress.value;
        if (!_quiet) {
          _progress.value = DataProgress(
            done: now.done,
            total: now.total,
            trouble: trouble,
          );
        }
        final waiting = _waiting = Completer<void>();
        final timer = Timer(_pause(_failures++), retry);
        final connected = _connected().listen((_) => retry(), onError: (_) {});
        await waiting.future;
        timer.cancel();
        unawaited(connected.cancel());
      }
    }
  }

  Future<String> _manifest() async {
    final answer = await _http
        .get(source.server.resolve(source.manifest))
        .timeout(_wait);
    if (answer.statusCode == 404 || answer.statusCode == 410) {
      throw const _Gone();
    }
    if (answer.statusCode != 200) throw _BadAnswer('${answer.statusCode}');
    return answer.body;
  }

  Future<List<DataFile>> _missing(
    DataBuild build,
    Iterable<String> paths,
  ) async => [
    for (final path in paths)
      if (build.files[path] case final file?)
        if (!(await _store?.has(file.sha256) ?? false)) file,
  ];

  /// Downloads the files of [paths] that aren't here.
  Future<void> _get(DataBuild build, Iterable<String> paths) async {
    final missing = await _missing(build, paths);
    if (missing.isEmpty) return;
    final total = missing.fold(0, (n, f) => n + f.bytes);
    var done = 0;
    void tell() {
      if (!_quiet) _progress.value = DataProgress(done: done, total: total);
    }

    tell();
    final rest = missing.iterator;
    Object? failed;
    Future<void> worker() async {
      while (failed == null && rest.moveNext()) {
        final file = rest.current;
        var counted = 0;
        try {
          final bytes = await _fetch(
            file,
            onBytes: (n) {
              counted += n;
              done += n;
              if (failed == null) tell();
            },
          );
          if (_store == null) _held[file.sha256] = bytes;
          _failures = 0;
        } on Object catch (e) {
          done -= counted;
          failed ??= e;
        }
      }
    }

    await Future.wait([for (var i = 0; i < _atOnce; i++) worker()]);
    if (failed case final e?) throw e;
  }

  /// In a browser, what was just downloaded for the app to open with, until it
  /// is read.
  final _held = <String, Uint8List>{};

  final _fetching = <String, Future<Uint8List>>{};

  /// Downloads [file] and keeps it; once, for whoever asks at the same time.
  Future<Uint8List> _fetch(DataFile file, {void Function(int bytes)? onBytes}) {
    final going = _fetching[file.sha256];
    if (going != null) {
      return going.then((bytes) {
        onBytes?.call(bytes.length);
        return bytes;
      });
    }
    return _fetching[file
        .sha256] = _fetchNow(file, onBytes ?? (_) {}).whenComplete(() {
      // Not `=>`: it would wait for the future it takes out, which is itself.
      _fetching.remove(file.sha256);
    });
  }

  Future<Uint8List> _fetchNow(
    DataFile file,
    void Function(int bytes) onBytes,
  ) async {
    final answer = await _http
        .send(http.Request('GET', source.server.resolve(file.address)))
        .timeout(_wait);
    final all = BytesBuilder(copy: false);
    await for (final some in answer.stream.timeout(_wait)) {
      all.add(some);
      if (answer.statusCode == 200) onBytes(some.length);
    }
    if (answer.statusCode != 200) {
      throw _BadAnswer('${answer.statusCode} for ${file.address}');
    }
    final bytes = all.takeBytes();
    if (sha256.convert(bytes).toString() != file.sha256) {
      throw _BadAnswer('something else at ${file.address}');
    }
    await _store?.write(file.sha256, bytes);
    return bytes;
  }
}

/// The server has no manifest of the format this app reads.
class _Gone implements Exception {
  const _Gone();
}

class _BadAnswer implements Exception {
  const _BadAnswer(this.what);

  final String what;

  @override
  String toString() => 'The server answered $what';
}
