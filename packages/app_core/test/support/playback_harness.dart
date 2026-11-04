import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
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

/// A [UserStateDataSource] that records what the player asks of it.
class RecordingUserState implements UserStateDataSource {
  RecordingUserState({AppSettings settings = const AppSettings()})
    : current = settings;

  AppSettings current;
  final _settings = StreamController<AppSettings>.broadcast();

  /// Every call the player makes, as `name:args`.
  final calls = <String>[];

  /// [savePlaybackPosition] calls.
  final saves = <({String id, Duration position, Duration duration})>[];

  /// Saved positions returned by [getPlaybackPosition].
  final positions = <String, PlaybackPositionItem>{};

  /// What [getRecentItems] returns.
  List<RecentItem> recents = [];

  /// While set, [clearPlaybackPosition] waits for it.
  Completer<void>? clearGate;

  void savePosition(String id, Duration position, {Duration? duration}) =>
      positions[id] = PlaybackPositionItem(
        lectureId: id,
        position: position,
        duration: duration ?? const Duration(seconds: 100),
        updatedAt: DateTime(2026),
      );

  List<String> get completions => [
    for (final c in calls)
      if (c.startsWith('markCompleted:')) c,
  ];

  List<String> get recorded => [
    for (final c in calls)
      if (c.startsWith('recordRecent:')) c,
  ];

  @override
  AppSettings get appSettings => current;

  @override
  Future<void> updateAppSettings(AppSettings settings) async {
    current = settings;
    _settings.add(settings);
  }

  @override
  Stream<AppSettings> watchAppSettings() => _settings.stream;

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    calls.add('clearPlaybackPosition:$lectureId');
    if (clearGate != null) await clearGate!.future;
  }

  @override
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
  }) async => calls.add('markCompleted:$lectureId@$durationSeconds');

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async {
    calls.add('getPlaybackPosition:$lectureId');
    return positions[lectureId];
  }

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {
    calls.add('savePlaybackPosition:$lectureId@${position.inMilliseconds}');
    saves.add((id: lectureId, position: position, duration: duration));
  }

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async =>
      calls.add('recordRecent:${target.key}');

  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();

  @override
  Future<List<RecentItem>> getRecentItems() async => recents;

  @override
  Future<List<CompletionItem>> getCompletions() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
  StubCatalog([this.lectures = const {}]);

  final Map<String, Lecture> lectures;
  Completer<void>? gate;

  @override
  Future<Lecture> getLecture(String lectureId) async {
    if (gate != null) await gate!.future;
    final l = lectures[lectureId];
    if (l == null) throw StateError('no lecture $lectureId');
    return l;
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
        nextLectureResolverProvider.overrideWithValue(this.resolver),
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
    bool forcePlay = false,
    Duration? startAt,
    bool startPlaying = true,
  }) => notifier.load(
    lecture,
    lecture.representations.first,
    seriesId: seriesId,
    forcePlay: forcePlay,
    startAt: startAt,
    startPlaying: startPlaying,
  );

  void dispose() => container.dispose();
}
