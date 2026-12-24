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
  FakeDownloadService({
    Iterable<DownloadedLecture> initial = const [],
    this.locations,
    this.audioVersion,
  }) {
    for (final d in initial) {
      _records[d.lectureId] = d;
    }
  }

  /// The audio version preferred now, as the real service is given it.
  String? Function()? audioVersion;

  final _records = <String, DownloadedLecture>{};
  final _changes = StreamController<void>.broadcast();

  /// Ids passed to [download], [cancel], [delete] and [removeAuto], in
  /// order.
  final downloaded = <String>[];
  final cancelled = <String>[];
  final deleted = <String>[];
  final removedAuto = <String>[];

  /// Every [download] call with its flags, in order.
  final requests = <({String id, bool auto, bool wifiOnly})>[];

  /// [requeueWaitingAuto] calls, in order.
  final requeued = <bool>[];

  /// The time the fake stamps records with; tests may move it.
  DateTime now = DateTime(2026);

  List<DownloadedLecture> get records => List.unmodifiable(_records.values);

  /// Adds or replaces [record] (as if another call changed it).
  void put(DownloadedLecture record) {
    _records[record.lectureId] = record;
    _changes.add(null);
  }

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

  /// Follows the same [downloadActionFor] rule as the real service.
  @override
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  }) async {
    downloaded.add(lecture.id);
    requests.add((id: lecture.id, auto: auto, wifiOnly: wifiOnly));
    final existing = _records[lecture.id];
    final version = lecture.mediaFor(audioVersion?.call())?.version;
    switch (downloadActionFor(existing, auto: auto, audioVersion: version)) {
      case DownloadAction.none:
        return;
      case DownloadAction.touch:
        _records[lecture.id] = existing!.copyWith(lastUsedAt: now);
      case DownloadAction.promote:
        _records[lecture.id] = existing!.copyWith(isAuto: false);
      case DownloadAction.create || DownloadAction.replace:
        _records[lecture.id] = DownloadedLecture(
          lectureId: lecture.id,
          title: lecture.title,
          filePath: '',
          downloadedAt: now,
          taskId: 'task-${lecture.id}',
          progress: 0,
          isAuto: auto,
          lastUsedAt: auto ? now : null,
          audioVersion: version,
        );
    }
    _changes.add(null);
  }

  @override
  DownloadedLecture? record(String lectureId) => _records[lectureId];

  @override
  List<DownloadedLecture> currentRecords() => records;

  /// Ids passed to [forgetUnplayable], in order.
  final forgotten = <String>[];

  @override
  Future<void> forgetUnplayable(String lectureId) async {
    forgotten.add(lectureId);
    if (_records.remove(lectureId) != null) _changes.add(null);
  }

  @override
  Future<void> removeAuto(String lectureId) async {
    removedAuto.add(lectureId);
    final r = _records[lectureId];
    if (r == null || !r.isAuto) return;
    _records.remove(lectureId);
    _changes.add(null);
  }

  @override
  Future<void> requeueWaitingAuto({required bool wifiOnly}) async =>
      requeued.add(wifiOnly);

  /// Like the real service, leaves a finished download alone.
  @override
  Future<void> cancel(String lectureId) async {
    cancelled.add(lectureId);
    if (_records[lectureId]?.isInProgress != true) return;
    _records.remove(lectureId);
    _changes.add(null);
  }

  /// Like the real service, also removes a download in progress (recorded
  /// in [deleted], not [cancelled]).
  @override
  Future<void> delete(String lectureId) async {
    deleted.add(lectureId);
    if (_records.remove(lectureId) != null) _changes.add(null);
  }

  @override
  Future<Uri?> localUri(String lectureId) async {
    final r = _records[lectureId];
    return r == null || r.isInProgress ? null : Uri.file(r.filePath);
  }

  /// Whether [pickLocation] is offered; false by default.
  bool customLocation = false;

  @override
  bool get supportsCustomLocation => customLocation;

  @override
  Future<bool> pickLocation() async => false;

  /// Where [clearLocation] clears the location, as the real service clears
  /// its settings repository; optional.
  FakeDownloadSettingsRepository? locations;

  /// How many times [clearLocation] was called.
  int locationClears = 0;

  @override
  Future<void> clearLocation() async {
    locationClears++;
    await locations?.clearLocation();
  }

  /// What [fileSize] answers, by lecture id (null when absent).
  final sizes = <String, int>{};

  @override
  Future<int?> fileSize(String lectureId) async => sizes[lectureId];

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose() => _changes.close();
}

/// A [DownloadSettingsRepository] held in memory (no Hive box).
class FakeDownloadSettingsRepository implements DownloadSettingsRepository {
  String? _uri;
  String? _name;
  final _changes = StreamController<void>.broadcast(sync: true);

  DownloadLocation get _current => (uri: _uri, name: _name);

  @override
  Stream<DownloadLocation> watch() {
    // Listens before adding the current value, like the real one, so no
    // change is missed.
    StreamSubscription<void>? sub;
    late final StreamController<DownloadLocation> out;
    out = StreamController<DownloadLocation>(
      onListen: () {
        sub = _changes.stream.listen((_) => out.add(_current));
        out.add(_current);
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  String? getLocationUri() => _uri;

  @override
  String? getLocationName() => _name;

  @override
  Future<void> setLocation(String uri, {required String name}) async {
    _uri = uri;
    _name = name;
    _changes.add(null);
  }

  @override
  Future<void> clearLocation() async {
    _uri = _name = null;
    _changes.add(null);
  }
}
