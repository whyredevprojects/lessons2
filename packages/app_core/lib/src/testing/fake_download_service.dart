import 'dart:async';

import 'package:data_models/data_models.dart';
import 'package:offline/offline.dart';

/// An in-memory [DownloadService] that records calls. A download stays in
/// progress until [finish]; [watchAll] feeds `allDownloadsProvider`:
///
/// ```dart
/// allDownloadsProvider.overrideWith((ref) => fake.watchAll()),
/// downloadServiceProvider.overrideWithValue(fake),
/// ```
class FakeDownloadService implements DownloadService {
  FakeDownloadService({Iterable<DownloadedLecture> initial = const []}) {
    for (final d in initial) {
      _records[d.lectureId] = d;
    }
  }

  final _records = <String, DownloadedLecture>{};
  final _changes = StreamController<void>.broadcast();

  /// Ids passed to [download], [cancel] and [delete], in order.
  final downloaded = <String>[];
  final cancelled = <String>[];
  final deleted = <String>[];

  List<DownloadedLecture> get records => List.unmodifiable(_records.values);

  Stream<List<DownloadedLecture>> watchAll() async* {
    yield records;
    yield* _changes.stream.map((_) => records);
  }

  /// Marks [lectureId]'s download finished.
  void finish(String lectureId) {
    final r = _records[lectureId];
    if (r == null) return;
    _records[lectureId] = r.copyWith(
      taskId: null,
      progress: 1,
      filePath: '/$lectureId',
    );
    _changes.add(null);
  }

  @override
  Future<void> download(Lecture lecture) async {
    downloaded.add(lecture.id);
    if (_records.containsKey(lecture.id)) return;
    _records[lecture.id] = DownloadedLecture(
      lectureId: lecture.id,
      title: lecture.title,
      filePath: '',
      downloadedAt: DateTime(2026),
      taskId: 'task-${lecture.id}',
      progress: 0,
    );
    _changes.add(null);
  }

  @override
  Future<void> cancel(String lectureId) async {
    cancelled.add(lectureId);
    if (_records.remove(lectureId) != null) _changes.add(null);
  }

  @override
  Future<void> delete(String lectureId) async {
    deleted.add(lectureId);
    if (_records.remove(lectureId) != null) _changes.add(null);
  }

  @override
  Future<Uri?> localUri(String lectureId) async {
    final r = _records[lectureId];
    return r == null || r.taskId != null ? null : Uri.file(r.filePath);
  }

  /// Whether [pickLocation] is offered; false by default.
  bool customLocation = false;

  @override
  bool get supportsCustomLocation => customLocation;

  @override
  Future<bool> pickLocation() async => false;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose() => _changes.close();

  @override
  DownloadRepository get downloadRepository => throw UnimplementedError();

  @override
  DownloadSettingsRepository get settingsRepository =>
      throw UnimplementedError();
}

/// A [DownloadSettingsRepository] held in memory (no Hive box).
class FakeDownloadSettingsRepository implements DownloadSettingsRepository {
  String? _uri;
  String? _name;

  @override
  String? getLocationUri() => _uri;

  @override
  String? getLocationName() => _name;

  @override
  Future<void> setLocation(String uri, {required String name}) async {
    _uri = uri;
    _name = name;
  }

  @override
  Future<void> clearLocationUri() async => _uri = _name = null;
}
