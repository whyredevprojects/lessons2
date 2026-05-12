import 'package:app_services/app_services.dart';
import 'package:app_shell/app_shell.dart';
import 'package:app_shell/app_shell_testing.dart';
import 'package:app_shell/src/audio/audio_player_port.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

void main() {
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

      expect(
        fakeUserState.callOrder,
        ['clearPlaybackPosition:lec1', 'markCompleted:lec1@100'],
        reason: 'clear must precede mark, and mark must use cached duration',
      );
    });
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
  String? localPath(String lectureId) => null;

  @override
  Future<void> init() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<void> download(Lecture lecture) => throw UnimplementedError();
  @override
  Future<void> cancel(String lectureId) => throw UnimplementedError();
  @override
  Future<void> delete(String lectureId) => throw UnimplementedError();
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
