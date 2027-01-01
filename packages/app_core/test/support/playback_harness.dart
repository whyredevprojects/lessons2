import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared test doubles for [PlaybackNotifier] tests.

Lecture lec(String id, {double durationSeconds = 100, bool media = true}) =>
    Lecture(
      id: id,
      title: id,
      durationSeconds: durationSeconds,
      representations: [
        if (media)
          MediaRepresentation(
            id: '${id}_r',
            url: 'https://x/$id.mp3',
            type: 'audio/mpeg',
          ),
      ],
    );

/// The shared in-memory user state, with filters over its call log and
/// saved positions 100 s long by default.
class RecordingUserState extends FakeUserStateDataSource {
  RecordingUserState({super.settings})
    : super(savedDuration: const Duration(seconds: 100));

  List<String> get completions => [
    for (final c in calls)
      if (c.startsWith('markCompleted:')) c,
  ];

  List<String> get recorded => [
    for (final c in calls)
      if (c.startsWith('recordRecent:')) c,
  ];
}

/// A session port that records [setActive] calls.
class RecordingSessionPort extends FakeAudioSessionPort {
  final active = <bool>[];

  @override
  Future<void> setActive(bool active) async => this.active.add(active);
}

/// A player whose [setSource] can be held ([sourceGate]) or made to fail
/// ([failSource]).
class ControllablePlayerPort extends FakeAudioPlayerPort {
  /// While set, setSource waits for it (after recording the call).
  Completer<void>? sourceGate;

  /// Returns whether setSource for [uri] fails.
  bool Function(Uri uri) failSource = (_) => false;

  /// Called when a source fails, before setSource throws (e.g. to report
  /// the failure on the event stream too, as just_audio does).
  void Function(Uri uri)? onFail;

  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) async {
    setSourceCalls.add(uri);
    if (sourceGate != null) await sourceGate!.future;
    if (failSource(uri)) {
      onFail?.call(uri);
      throw StateError('cannot open $uri');
    }
    emitProcessingState(AudioProcessingState.ready);
  }
}

/// "Next" from a map; can be held ([gate]) or made to throw ([error]).
class StubResolver implements NextLectureResolver {
  StubResolver([Map<String, (Lecture, String?)?>? next]) : next = next ?? {};

  final Map<String, (Lecture, String?)?> next;
  final calls = <(String, String?)>[];
  Completer<void>? gate;
  Object? error;

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    calls.add((finished.id, seriesId));
    if (gate != null) await gate!.future;
    if (error != null) throw error!;
    return next[finished.id];
  }
}

/// A catalog that serves [lectures]; [getLecture] can be held or throw.
class StubCatalog implements ContentDataSource {
  StubCatalog([this.lectures = const {}, this.series = const {}]);

  final Map<String, Lecture> lectures;
  final Map<String, Series> series;
  Completer<void>? gate;

  @override
  Future<Lecture> getLecture(String lectureId) async {
    if (gate != null) await gate!.future;
    final l = lectures[lectureId];
    if (l == null) throw StateError('no lecture $lectureId');
    return l;
  }

  @override
  Future<Series> getSeries(String seriesId) async {
    final s = series[seriesId];
    if (s == null) {
      throw ContentNotFoundException(kind: 'series', id: seriesId);
    }
    return s;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class PlaybackHarness {
  PlaybackHarness({
    RecordingUserState? userState,
    ControllablePlayerPort? player,
    StubResolver? resolver,
    StubCatalog? catalog,
    FakeDownloadService? downloads,
    bool autoplay = true,
    AlternateAudio? alternateAudio,
    bool realNextLecture = false,
  }) : userState =
           userState ??
           RecordingUserState(settings: AppSettings(autoplayNext: autoplay)),
       player = player ?? ControllablePlayerPort(),
       resolver = resolver ?? StubResolver(),
       catalog = catalog ?? StubCatalog(),
       downloads = downloads ?? FakeDownloadService() {
    container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(this.player),
        audioSessionPortProvider.overrideWithValue(session),
        userStateDataSourceProvider.overrideWithValue(this.userState),
        downloadServiceProvider.overrideWithValue(this.downloads),
        contentDataSourceProvider.overrideWithValue(this.catalog),
        nextLectureResolverProvider.overrideWithValue(
          realNextLecture ? NextLectureFinder(this.catalog) : this.resolver,
        ),
        if (alternateAudio != null)
          alternateAudioProvider.overrideWithValue(alternateAudio),
      ],
    );
  }

  final RecordingUserState userState;
  final ControllablePlayerPort player;
  final StubResolver resolver;
  final StubCatalog catalog;
  final FakeDownloadService downloads;
  final session = RecordingSessionPort();
  late final ProviderContainer container;

  PlaybackNotifier get notifier => container.read(playbackProvider.notifier);
  PlaybackState get state => container.read(playbackProvider);

  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
  }) => notifier.load(
    lecture,
    seriesId: seriesId,
    startAt: startAt,
    startPlaying: startPlaying,
  );

  void dispose() => container.dispose();
}
