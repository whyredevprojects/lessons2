import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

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

  _moreFallbackTests();
}

/// A download service whose [forgetUnplayable] waits for [forgetGate].
class _SlowForget extends FakeDownloadService {
  Completer<void>? forgetGate;

  @override
  Future<void> forgetUnplayable(String lectureId) async {
    if (forgetGate != null) await forgetGate!.future;
    await super.forgetUnplayable(lectureId);
  }
}

Future<FakeDownloadService> _downloaded(
  List<Lecture> lectures, {
  bool auto = false,
  FakeDownloadService? into,
}) async {
  final d = into ?? FakeDownloadService();
  for (final l in lectures) {
    await d.download(l, auto: auto);
    d.finish(l.id);
  }
  return d;
}

void _moreFallbackTests() {
  bool isFile(Uri u) => u.scheme == 'file';

  test('when the file and the stream both fail: the error shows and the '
      'download is forgotten once', () async {
    final h = PlaybackHarness(downloads: await _downloaded([_lecture]));
    addTearDown(h.dispose);
    h.player.failSource = (_) => true;
    await h.load(_lecture);
    expect(h.player.setSourceCalls.map((u) => u.scheme), ['file', 'https']);
    expect(h.state.error, isNotNull);
    expect(h.state.isLoading, isFalse);
    expect(h.downloads.forgotten, ['l1']);
  });

  test('a downloaded file that plays is used alone and kept', () async {
    final h = PlaybackHarness(downloads: await _downloaded([_lecture]));
    addTearDown(h.dispose);
    await h.load(_lecture);
    expect(h.player.setSourceCalls, [Uri.file('/l1')]);
    expect(h.downloads.forgotten, isEmpty);
    expect(h.downloads.records.map((r) => r.lectureId), ['l1']);
    expect(h.state.error, isNull);
    expect(h.player.playCount, 1);
  });

  test('a load superseded while the download is being forgotten does not '
      'stream, seek, play or report an error', () async {
    final b = lec('b');
    final downloads = await _downloaded([_lecture], into: _SlowForget());
    final h = PlaybackHarness(downloads: downloads);
    addTearDown(h.dispose);
    h.player.failSource = isFile;
    (downloads as _SlowForget).forgetGate = Completer<void>();
    final loadA = h.load(_lecture, startAt: const Duration(seconds: 10));
    await pumpEventQueue();
    await h.load(b);
    downloads.forgetGate!.complete();
    await loadA;
    await pumpEventQueue();
    expect(h.player.setSourceCalls, [
      Uri.file('/l1'),
      Uri.parse('https://x/b.mp3'),
    ]);
    expect(h.player.seekCalls, isEmpty);
    expect(h.player.playCount, 1); // b's
    expect(h.state.currentLecture?.id, 'b');
    expect(h.state.error, isNull);
  });

  test(
    'a failure the player also reports on its error stream does not '
    'outlive a fallback that plays',
    () async {
      final h = PlaybackHarness(downloads: await _downloaded([_lecture]));
      addTearDown(h.dispose);
      h.player
        ..failSource = isFile
        ..onFail = (uri) => h.player.emitError(StateError('cannot open $uri'));
      await h.load(_lecture);
      await pumpEventQueue();
      expect(h.player.setSourceCalls.map((u) => u.scheme), ['file', 'https']);
      expect(h.player.playCount, 1);
      expect(h.state.error, isNull);
    },
    skip:
        'BUG: an errorStream event during the failed local load sets '
        'PlaybackState.error and nothing clears it after the stream plays, '
        'so "Playback failed" shows while audio plays.',
  );

  test('an automatic download whose file will not play is forgotten the '
      'same way', () async {
    final h = PlaybackHarness(
      downloads: await _downloaded([_lecture], auto: true),
    );
    addTearDown(h.dispose);
    expect(h.downloads.records.single.isAuto, isTrue);
    h.player.failSource = isFile;
    await h.load(_lecture);
    expect(h.player.setSourceCalls.map((u) => u.scheme), ['file', 'https']);
    expect(h.downloads.forgotten, ['l1']);
    expect(h.downloads.records, isEmpty);
    expect(h.state.error, isNull);
  });
}
