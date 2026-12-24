import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/app_settings_provider.dart';
import '../providers/audio_version_providers.dart';
import '../providers/infrastructure_providers.dart';
import '../providers/offline_providers.dart';
import '../providers/playback_providers.dart';
import '../providers/playback_state.dart';
import 'auto_download_policy.dart';
import 'auto_download_tracker.dart';

part 'auto_download_controller.g.dart';

/// How much of a class must be heard (audio time) before it and the
/// classes after it are downloaded automatically. Tests shorten it.
@Riverpod(keepAlive: true)
Duration autoDownloadThreshold(Ref ref) => const Duration(seconds: 25);

/// Automatic downloads: once enough of a class has been heard, downloads it
/// and the classes due after it, and removes the oldest automatic
/// downloads beyond the number kept. State: the ids it protects (the class
/// it last planned for and those after it).
///
/// Shells start it once, next to `restoreLast()`, and keep it alive with a
/// lasting `ref.listen` (a provider nothing listens to stops getting
/// updates). While the setting is off it only follows playback: it never
/// touches the download service. Not available where downloads aren't
/// managed (web).
@Riverpod(keepAlive: true)
class AutoDownloadController extends _$AutoDownloadController {
  late ListeningTracker _tracker;

  /// Plans and removals run one at a time, in order.
  Future<void> _queue = Future.value();

  /// Bumped on each on/off change: work started before it stops.
  int _generation = 0;

  /// Ids this session downloaded automatically, each with whether it was
  /// still in progress when last seen. One that vanishes while in progress
  /// without the controller removing it (it failed) is not downloaded ahead
  /// again this session, so an offline run doesn't retry it every class. A
  /// finished one that goes (file deleted, removed in settings) or one the
  /// user made theirs is simply forgotten.
  final _enqueued = <String, bool>{};
  final _doNotRetry = <String>{};

  void _refreshEnqueued(List<DownloadedLecture> records) {
    final byId = {for (final r in records) r.lectureId: r};
    for (final id in _enqueued.keys.toList()) {
      final r = byId[id];
      if (r == null) {
        if (_enqueued.remove(id)!) _doNotRetry.add(id);
      } else if (!r.isAuto) {
        _enqueued.remove(id);
      } else {
        _enqueued[id] = r.isInProgress;
      }
    }
  }

  /// Removes every automatic download (finished or not), whether or not
  /// the feature is on: the settings' "Remove automatic downloads".
  Future<void> removeAll() => _enqueueJob(
    () => _removeAutosWhere((r) => r.isAuto),
    stillValid: () => ref.mounted,
  );

  /// Removes the automatic downloads [which] selects, one at a time.
  Future<void> _removeAutosWhere(
    bool Function(DownloadedLecture r) which,
  ) async {
    final service = _service;
    for (final r in service.currentRecords()) {
      if (!which(r)) continue;
      _enqueued.remove(r.lectureId);
      await service.removeAuto(r.lectureId);
    }
  }

  @override
  Set<String> build() {
    if (!ref.watch(downloadsSupportedProvider)) return const {};
    _tracker = ListeningTracker(ref.watch(autoDownloadThresholdProvider));

    ref.listen(playbackProvider, (_, next) => _onPlayback(next));
    ref.listen(
      appSettingsProvider.select((s) => s.autoDownload),
      (_, on) => _onEnabledChanged(on),
    );
    ref.listen(appSettingsProvider.select((s) => s.autoDownloadMaxKept), (
      previous,
      maxKept,
    ) {
      if (_enabled && (previous == null || maxKept < previous)) {
        _schedule(_evict);
      }
    });
    ref.listen(appSettingsProvider.select((s) => s.autoDownloadWifiOnly), (
      _,
      wifiOnly,
    ) {
      if (_enabled) {
        _schedule((gen) => _service.requeueWaitingAuto(wifiOnly: wifiOnly));
      }
    });

    // The class playing and those after it, in the version now preferred.
    ref.listen(preferredAudioVersionProvider, (_, _) {
      final playback = ref.read(playbackProvider);
      if (_enabled && _tracker.hasReached(playback.currentLecture?.id)) {
        _planFor(playback);
      }
    });

    _onPlayback(ref.read(playbackProvider));
    // Once at start: settle what was kept beyond the limit last time.
    if (_enabled) _schedule(_evict);
    return const {};
  }

  bool get _enabled => ref.read(appSettingsProvider).autoDownload;

  /// The download service, read only when there is work (never while off).
  DownloadService get _service => ref.read(downloadServiceProvider);

  bool _stillOn(int gen) => ref.mounted && gen == _generation && _enabled;

  void _onPlayback(PlaybackState playback) {
    final reached = _tracker.add(playback);
    if (reached != null && _enabled) _planFor(playback);
  }

  void _onEnabledChanged(bool on) {
    _generation++;
    if (on) {
      _schedule(_evict);
      final playback = ref.read(playbackProvider);
      if (_tracker.hasReached(playback.currentLecture?.id)) {
        _planFor(playback);
      }
    } else {
      state = const {};
      // Stop automatic downloads in flight; keep the finished ones (they
      // still play offline, and rotate again if turned back on).
      final gen = _generation;
      _enqueueJob(
        () => _removeAutosWhere((r) => r.isAuto && r.isInProgress),
        stillValid: () => ref.mounted && gen == _generation,
      );
    }
  }

  void _planFor(PlaybackState playback) {
    final current = playback.currentLecture;
    if (current == null) return;
    final seriesId = playback.seriesId;
    _schedule((gen) => _plan(current, seriesId, gen));
  }

  void _schedule(Future<void> Function(int gen) job) {
    final gen = _generation;
    _enqueueJob(() => job(gen), stillValid: () => _stillOn(gen));
  }

  /// Chains [job] onto the queue; it runs only if [stillValid] holds when
  /// its turn comes. The returned future completes when this job settles.
  Future<void> _enqueueJob(
    Future<void> Function() job, {
    required bool Function() stillValid,
  }) {
    return _queue = _queue
        .then((_) async {
          if (stillValid()) await job();
        })
        .catchError((Object _) {
          // A failed run (offline, storage error) is retried at the next one.
        });
  }

  /// Downloads [current] and the classes due after it, making room first.
  Future<void> _plan(Lecture current, String? seriesId, int gen) async {
    final service = _service;
    final settings = ref.read(appSettingsProvider);
    final ahead = effectiveLookAhead(
      settings.autoDownloadLookAhead,
      settings.autoDownloadMaxKept,
    );

    _refreshEnqueued(service.currentRecords());

    final window = <Lecture>[current];
    final seen = {current.id};
    var cursor = current;
    var cursorSeries = seriesId;
    while (window.length <= ahead) {
      final (Lecture, String?)? next;
      try {
        // Read at walk time: a shell may change what "next" means.
        next = await ref
            .read(nextLectureResolverProvider)
            .findNext(cursor, seriesId: cursorSeries);
      } on Object {
        break; // offline, or the catalog failed: download what we have
      }
      if (!_stillOn(gen)) return;
      if (next == null) break;
      final (lecture, nextSeries) = next;
      if (!seen.add(lecture.id) || lecture.playableMedia == null) break;
      if (!_doNotRetry.contains(lecture.id)) window.add(lecture);
      cursor = lecture;
      cursorSeries = nextSeries;
    }

    state = {for (final l in window) l.id};
    final records = service.currentRecords();
    final byId = {for (final r in records) r.lectureId: r};
    final incoming = window.where((l) => !byId.containsKey(l.id)).length;
    await _evict(gen, incoming: incoming);

    for (final lecture in window) {
      if (!_stillOn(gen)) return;
      if (lecture.playableMedia == null) continue;
      final existing = byId[lecture.id];
      await service.download(
        lecture,
        auto: true,
        wifiOnly: ref.read(appSettingsProvider).autoDownloadWifiOnly,
      );
      if (existing == null) _enqueued[lecture.id] = true;
    }
  }

  /// Removes automatic downloads beyond the number kept (making room for
  /// [incoming] more), never the class playing or those due after it.
  Future<void> _evict(int gen, {int incoming = 0}) async {
    final service = _service;
    final completions = await ref
        .read(userStateDataSourceProvider)
        .getCompletions();
    if (!_stillOn(gen)) return;
    final playing = ref.read(playbackProvider).currentLecture?.id;
    // Read now, not from a stream: see the class doc.
    final records = service.currentRecords();
    _refreshEnqueued(records);
    final ids = idsToEvict(
      records: records,
      protectedIds: {...state, if (playing != null) playing},
      completedIds: {for (final c in completions) c.lectureId},
      maxKept: ref.read(appSettingsProvider).autoDownloadMaxKept,
      incoming: incoming,
    );
    for (final id in ids) {
      if (!_stillOn(gen)) return;
      _enqueued.remove(id);
      await service.removeAuto(id);
    }
  }
}
