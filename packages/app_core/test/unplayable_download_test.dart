import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

/// A player that can't open on-device files (as when a file was removed
/// from a picked folder) but streams fine.
class _NoLocalFiles extends FakeAudioPlayerPort {
  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) async {
    await super.setSource(uri, mediaId: mediaId, title: title, album: album);
    if (uri.scheme != 'https') throw StateError('cannot open $uri');
  }
}

class _UserState implements UserStateDataSource {
  @override
  AppSettings get appSettings => const AppSettings();
  @override
  Stream<AppSettings> watchAppSettings() => const Stream.empty();
  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async =>
      null;
  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}
  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _lecture = Lecture(
  id: 'l1',
  title: 'Class',
  durationSeconds: 60,
  representations: [
    MediaRepresentation(id: 'r', url: 'https://x/l1.mp3', type: 'audio'),
  ],
);

void main() {
  test('a downloaded file that will not play is forgotten and the class '
      'streams', () async {
    final port = _NoLocalFiles();
    final downloads = FakeDownloadService();
    await downloads.download(_lecture);
    downloads.finish('l1');
    final container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(port),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(_UserState()),
        downloadServiceProvider.overrideWithValue(downloads),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(playbackProvider.notifier)
        .load(_lecture, _lecture.representations.first);

    expect(port.setSourceCalls.map((u) => u.scheme), ['file', 'https']);
    expect(downloads.forgotten, ['l1']);
    expect(downloads.records, isEmpty);
    expect(container.read(playbackProvider).error, isNull);
  });
}
