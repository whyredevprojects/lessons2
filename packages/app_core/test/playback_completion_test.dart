import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

void main() {
  _supersededLoadTests();
  _restoreTests();
  group('PlaybackNotifier on lecture finished', () {
    test('clears saved position then marks completed (in that order) '
        'with the cached duration', () async {
      final fakePlayer = FakeAudioPlayerPort();
      final fakeSession = FakeAudioSessionPort();
      final fakeUserState = _RecordingUserStateDataSource();
      final fakeDownload = _NoopDownloadService();

      final container = ProviderContainer(
        overrides: [
          audioPlayerPortProvider.overrideWithValue(fakePlayer),
          audioSessionPortProvider.overrideWithValue(fakeSession),
          userStateDataSourceProvider.overrideWithValue(fakeUserState),
          downloadServiceProvider.overrideWithValue(fakeDownload),
          contentDataSourceProvider.overrideWithValue(
            _UnusedContentDataSource(),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Triggers build() and subscribes the listeners on the fake streams.
      final notifier = container.read(playbackProvider.notifier);

      const lecture = Lecture(
        id: 'lec1',
        title: 'Test Lecture',
        durationSeconds: 100,
        representations: [
          MediaRepresentation(
            id: 'r',
            url: 'https://example.com/a.mp3',
            type: 'audio',
          ),
        ],
      );
      await notifier.load(lecture, lecture.representations.first);

      fakePlayer.emitProcessingState(AudioProcessingState.completed);

      // Drain the unawaited orchestration future and the autoplay-off
      // fall-through.
      await pumpEventQueue();

      expect(fakeUserState.callOrder, [
        'clearPlaybackPosition:lec1',
        'markCompleted:lec1@100',
      ], reason: 'clear must precede mark, and mark must use cached duration');
    });
  });
}

class _SlowSourcePort extends FakeAudioPlayerPort {
  final pending = <Completer<void>>[];

  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) async {
    final c = Completer<void>();
    pending.add(c);
    await super.setSource(uri, mediaId: mediaId, title: title, album: album);
    await c.future;
  }
}

Lecture _lec(String id) => Lecture(
  id: id,
  title: id,
  durationSeconds: 100,
  representations: [
    MediaRepresentation(
      id: '${id}_r',
      url: 'https://x/$id.mp3',
      type: 'audio/mpeg',
    ),
  ],
);

void _supersededLoadTests() {
  test('a superseded load neither seeks, plays nor reports an error', () async {
    final port = _SlowSourcePort();
    final container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(port),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(
          _RecordingUserStateDataSource(),
        ),
        downloadServiceProvider.overrideWithValue(_NoopDownloadService()),
        contentDataSourceProvider.overrideWithValue(_UnusedContentDataSource()),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(playbackProvider.notifier);
    final a = _lec('a');
    final b = _lec('b');

    final loadA = notifier.load(
      a,
      a.representations.first,
      startAt: const Duration(seconds: 10),
    );
    await pumpEventQueue();
    final loadB = notifier.load(
      b,
      b.representations.first,
      startAt: const Duration(seconds: 20),
    );
    await pumpEventQueue();
    // A's source finishes (or fails) after B started loading.
    port.pending[0].completeError(Exception('interrupted'));
    await loadA;
    expect(container.read(playbackProvider).error, isNull);
    expect(port.seekCalls, isEmpty);
    expect(port.playCount, 0);

    port.pending[1].complete();
    await loadB;
    expect(port.seekCalls, [const Duration(seconds: 20)]);
    expect(port.playCount, 1);
    expect(container.read(playbackProvider).currentLecture?.id, 'b');
  });
}

class _RestoreUserState extends _RecordingUserStateDataSource {
  _RestoreUserState({this.recents = const [], this.positions = const {}});
  final List<RecentItem> recents;
  final Map<String, Duration> positions;

  @override
  Future<List<RecentItem>> getRecentItems() async => recents;

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async {
    final p = positions[lectureId];
    return p == null
        ? null
        : PlaybackPositionItem(
          lectureId: lectureId,
          position: p,
          duration: const Duration(seconds: 100),
          updatedAt: DateTime(2026),
        );
  }
}

class _Catalog extends _UnusedContentDataSource {
  @override
  Future<Lecture> getLecture(String lectureId) async => _lec(lectureId);
}

void _restoreTests() {
  group('restoreLast', () {
    (ProviderContainer, FakeAudioPlayerPort, FakeAudioSessionPort) make(
      _RestoreUserState userState,
    ) {
      final port = FakeAudioPlayerPort();
      final session = FakeAudioSessionPort();
      final c = ProviderContainer(
        overrides: [
          audioPlayerPortProvider.overrideWithValue(port),
          audioSessionPortProvider.overrideWithValue(session),
          userStateDataSourceProvider.overrideWithValue(userState),
          downloadServiceProvider.overrideWithValue(_NoopDownloadService()),
          contentDataSourceProvider.overrideWithValue(_Catalog()),
        ],
      );
      addTearDown(c.dispose);
      return (c, port, session);
    }

    RecentItem recent(String key, int minute) => RecentItem(
      targetKey: key,
      title: key,
      playedAt: DateTime(2026, 1, 1, 0, minute),
    );

    test('loads the latest class paused at its saved position', () async {
      final (c, port, _) = make(
        _RestoreUserState(
          recents: [
            recent('lecture:old', 1),
            recent('series:s', 9),
            recent('lecture:new', 5),
          ],
          positions: {'new': const Duration(seconds: 42)},
        ),
      );
      await c.read(playbackProvider.notifier).restoreLast();
      expect(c.read(playbackProvider).currentLecture?.id, 'new');
      expect(c.read(playbackProvider).isLoading, isFalse);
      expect(port.seekCalls, [const Duration(seconds: 42)]);
      expect(port.playCount, 0);
    });

    test('a finished class (no saved position) is not restored', () async {
      final (c, port, _) = make(
        _RestoreUserState(recents: [recent('lecture:new', 5)]),
      );
      await c.read(playbackProvider.notifier).restoreLast();
      expect(c.read(playbackProvider).currentLecture, isNull);
      expect(port.setSourceCalls, isEmpty);
    });

    test(
      'nothing happens once something is loaded, or a second time',
      () async {
        final user = _RestoreUserState(
          recents: [recent('lecture:new', 5)],
          positions: {'new': const Duration(seconds: 42)},
        );
        final (c, port, _) = make(user);
        final n = c.read(playbackProvider.notifier);
        final other = _lec('other');
        await n.load(other, other.representations.first);
        await n.restoreLast();
        expect(c.read(playbackProvider).currentLecture?.id, 'other');
        expect(port.setSourceCalls, hasLength(1));
      },
    );
  });
}

class _RecordingUserStateDataSource implements UserStateDataSource {
  final List<String> callOrder = [];

  @override
  Future<void> clearPlaybackPosition(String lectureId) async {
    callOrder.add('clearPlaybackPosition:$lectureId');
  }

  @override
  Future<void> markCompleted(
    String lectureId, {
    required int durationSeconds,
  }) async {
    callOrder.add('markCompleted:$lectureId@$durationSeconds');
  }

  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async =>
      null;

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {}

  @override
  AppSettings get appSettings => const AppSettings();

  @override
  Future<void> updateAppSettings(AppSettings settings) async {}

  @override
  Stream<AppSettings> watchAppSettings() => Stream.value(const AppSettings());

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}

  @override
  Future<void> removeRecent(UserTarget target) async {}

  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();

  @override
  Stream<bool> watchRecent(UserTarget target) => const Stream.empty();

  // --- Unused by this test path ---
  @override
  Future<void> addFavorite(UserTarget target, String displayTitle) =>
      throw UnimplementedError();
  @override
  Future<List<FavoriteItem>> getFavorites() => throw UnimplementedError();
  @override
  Future<bool> isFavorited(UserTarget target) => throw UnimplementedError();
  @override
  Future<void> removeFavorite(UserTarget target) => throw UnimplementedError();
  @override
  Stream<List<FavoriteItem>> watchFavorites() => throw UnimplementedError();
  @override
  Stream<bool> watchFavorite(UserTarget target) => throw UnimplementedError();
  @override
  Future<List<RecentItem>> getRecentItems() => throw UnimplementedError();
  @override
  Stream<PlaybackPositionItem?> watchPlaybackPosition(String lectureId) =>
      throw UnimplementedError();
  @override
  Future<void> markUncompleted(String lectureId) => throw UnimplementedError();
  @override
  Future<bool> isCompleted(String lectureId) => throw UnimplementedError();
  @override
  Stream<bool> watchCompleted(String lectureId) => throw UnimplementedError();
  @override
  Future<List<CompletionItem>> getCompletions() => throw UnimplementedError();
  @override
  Stream<List<CompletionItem>> watchCompletions() => throw UnimplementedError();
  @override
  Future<void> resetCompletions(List<String> lectureIds) =>
      throw UnimplementedError();
}

class _NoopDownloadService implements DownloadService {
  @override
  Future<Uri?> localUri(String lectureId) async => null;

  @override
  Future<void> init() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  }) => throw UnimplementedError();
  @override
  List<DownloadedLecture> currentRecords() => const [];
  @override
  Future<void> forgetUnplayable(String lectureId) => throw UnimplementedError();
  @override
  Future<void> removeAuto(String lectureId) => throw UnimplementedError();
  @override
  Future<void> requeueWaitingAuto({required bool wifiOnly}) =>
      throw UnimplementedError();
  @override
  Future<void> cancel(String lectureId) => throw UnimplementedError();
  @override
  Future<void> delete(String lectureId) => throw UnimplementedError();
  @override
  bool get supportsCustomLocation => false;
  @override
  Future<bool> pickLocation() => throw UnimplementedError();
  @override
  DownloadRepository get downloadRepository => throw UnimplementedError();
  @override
  DownloadSettingsRepository get settingsRepository =>
      throw UnimplementedError();
}

class _UnusedContentDataSource implements ContentDataSource {
  @override
  Future<List<NavigationChild>> getChildren(UserTarget target) =>
      throw UnimplementedError();
  @override
  Future<HomeData> getHomeData() => throw UnimplementedError();
  @override
  Future<Lecture> getLecture(String lectureId) => throw UnimplementedError();
  @override
  Future<MetaTag> getMetaTag(String id) => throw UnimplementedError();
  @override
  Future<NavigationTag> getNavigationTag(String id) =>
      throw UnimplementedError();
  @override
  Future<Series> getSeries(String seriesId) => throw UnimplementedError();
  @override
  Future<List<Lecture>> getSeriesLectures(String seriesId) =>
      throw UnimplementedError();
  @override
  Future<List<NavigationCrumb>> resolveTags(List<UserTarget> targets) =>
      throw UnimplementedError();
}
