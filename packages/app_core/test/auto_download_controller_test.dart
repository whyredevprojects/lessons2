import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

Lecture _lec(String id) => Lecture(
  id: id,
  title: id,
  durationSeconds: 600,
  representations: [
    MediaRepresentation(id: '${id}_r', url: 'https://x/$id.mp3', type: 'audio'),
  ],
);

final _chain = [for (var i = 1; i <= 6; i++) _lec('l$i')];

/// "Next" is the following class in [_chain]; records each call.
class _Resolver implements NextLectureResolver {
  final calls = <(String, String?)>[];

  /// While set, findNext waits for it.
  Completer<void>? gate;

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    calls.add((finished.id, seriesId));
    if (gate != null) await gate!.future;
    final i = _chain.indexWhere((l) => l.id == finished.id);
    if (i < 0 || i + 1 >= _chain.length) return null;
    return (_chain[i + 1], seriesId);
  }
}

class _UserState implements UserStateDataSource {
  _UserState(this.current);

  AppSettings current;
  final _settings = StreamController<AppSettings>.broadcast();
  List<CompletionItem> completions = [];

  /// While set, getCompletions waits for it.
  Completer<void>? completionsGate;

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
  Future<List<CompletionItem>> getCompletions() async {
    if (completionsGate != null) await completionsGate!.future;
    return completions;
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
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}
  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DownloadedLecture _auto(String id, {int day = 1, bool inProgress = false}) =>
    DownloadedLecture(
      lectureId: id,
      title: id,
      filePath: inProgress ? '' : '/$id',
      downloadedAt: DateTime(2025, 1, day),
      taskId: inProgress ? 'task-$id' : null,
      isAuto: true,
    );

class _Harness {
  _Harness({
    bool enabled = true,
    int lookAhead = 2,
    int maxKept = 10,
    List<DownloadedLecture> initial = const [],
  }) : downloads = FakeDownloadService(initial: initial),
       userState = _UserState(
         AppSettings(
           autoDownload: enabled,
           autoDownloadLookAhead: lookAhead,
           autoDownloadMaxKept: maxKept,
         ),
       ) {
    container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(userState),
        downloadServiceProvider.overrideWithValue(downloads),
        allDownloadsProvider.overrideWith((ref) => downloads.watchAll()),
        nextLectureResolverProvider.overrideWithValue(resolver),
        autoDownloadThresholdProvider.overrideWithValue(
          const Duration(seconds: 1),
        ),
        downloadsSupportedProvider.overrideWithValue(true),
      ],
    );
  }

  final player = FakeAudioPlayerPort();
  final resolver = _Resolver();
  final FakeDownloadService downloads;
  final _UserState userState;
  late final ProviderContainer container;

  /// Starts the controller the way shells do: a lasting listen.
  void start() => container.listen(autoDownloadControllerProvider, (_, __) {});

  PlaybackNotifier get playback => container.read(playbackProvider.notifier);

  /// Plays [lecture] for [ms] of audio in 200 ms updates.
  Future<void> listen(
    Lecture lecture, {
    int ms = 1200,
    String? seriesId,
  }) async {
    await playback.load(
      lecture,
      lecture.representations.first,
      seriesId: seriesId,
    );
    player.emitProcessingState(AudioProcessingState.ready);
    player.emitPlaying(true);
    for (var p = 0; p <= ms; p += 200) {
      player.emitPosition(Duration(milliseconds: p));
    }
    await pumpEventQueue();
  }

  Future<void> setEnabled(bool on) async {
    await container.read(appSettingsProvider.notifier).setAutoDownload(on);
    await pumpEventQueue();
  }

  List<String> get autoRequested => [
    for (final r in downloads.requests)
      if (r.auto) r.id,
  ];

  Set<String> get recordIds => {for (final r in downloads.records) r.lectureId};

  void dispose() => container.dispose();
}

void main() {
  test('after the threshold, downloads the class and the next N', () async {
    final h = _Harness()..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);

    expect(h.autoRequested, ['l1', 'l2', 'l3']);
    expect(h.downloads.requests.every((r) => r.wifiOnly), isTrue);
    expect(h.downloads.records.every((r) => r.isAuto), isTrue);
    expect(h.container.read(autoDownloadControllerProvider), {
      'l1',
      'l2',
      'l3',
    });
  });

  test('before the threshold nothing is downloaded', () async {
    final h = _Harness()..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0], ms: 800);
    expect(h.downloads.requests, isEmpty);
  });

  test('while off: no downloads, no removals, even over the limit', () async {
    final h = _Harness(
      enabled: false,
      maxKept: 2,
      initial: [_auto('a'), _auto('b'), _auto('c')],
    )..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    expect(h.downloads.requests, isEmpty);
    expect(h.downloads.removedAuto, isEmpty);
    expect(h.recordIds, {'a', 'b', 'c'});
  });

  test('the walk follows the series the class is played in', () async {
    final h = _Harness()..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0], seriesId: 's1');
    expect(h.resolver.calls, [('l1', 's1'), ('l2', 's1')]);
  });

  test('look-ahead is capped one below what is kept', () async {
    final h = _Harness(lookAhead: 5, maxKept: 2)..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    expect(h.autoRequested, ['l1', 'l2']);
  });

  test("makes room by removing the oldest automatic downloads, never the "
      "user's", () async {
    final manual = _auto('mine', day: 1).copyWith(isAuto: false);
    final h = _Harness(
      maxKept: 4,
      initial: [
        manual,
        _auto('older', day: 1),
        _auto('old', day: 2),
        _auto('newer', day: 9),
      ],
    )..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    // 3 kept + 3 incoming over a limit of 4: two go, oldest first.
    expect(h.downloads.removedAuto, ['older', 'old']);
    expect(h.recordIds, containsAll(['mine', 'newer', 'l1', 'l2', 'l3']));
  });

  test('completed classes go before others', () async {
    final h = _Harness(
      maxKept: 4,
      initial: [_auto('old', day: 1), _auto('done', day: 5)],
    );
    h.userState.completions = [
      CompletionItem(lectureId: 'done', completedAt: DateTime(2025)),
    ];
    h.start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    expect(h.downloads.removedAuto, ['done']);
  });

  test('a class made the user\'s while a removal is pending is kept', () async {
    final h = _Harness(maxKept: 3, initial: [_auto('x', day: 1)])..start();
    addTearDown(h.dispose);
    h.userState.completionsGate = Completer<void>();
    await h.listen(_chain[0]);
    // The plan is waiting on completions; the user taps Download on x.
    await h.downloads.download(_lec('x'));
    h.userState.completionsGate!.complete();
    await pumpEventQueue();
    expect(
      h.downloads.records.firstWhere((r) => r.lectureId == 'x').isAuto,
      isFalse,
    );
    expect(h.recordIds, contains('x'));
  });

  test('started by a single read, it still follows playback and sees new '
      'records', () async {
    final h = _Harness(maxKept: 3);
    addTearDown(h.dispose);
    h.container.read(autoDownloadControllerProvider);
    h.downloads.put(_auto('late', day: 1));
    await h.listen(_chain[0]);
    expect(h.autoRequested, ['l1', 'l2', 'l3']);
    expect(h.downloads.removedAuto, ['late']);
  });

  test('startup removal never takes the class that is loaded', () async {
    final h = _Harness(
      maxKept: 2,
      initial: [_auto('l1', day: 1), _auto('a', day: 2), _auto('b', day: 3)],
    );
    addTearDown(h.dispose);
    // restoreLast() loaded l1 paused before the controller started.
    await h.playback.load(
      _chain[0],
      _chain[0].representations.first,
      startPlaying: false,
    );
    h.start();
    await pumpEventQueue();
    expect(h.downloads.removedAuto, ['a']);
    expect(h.recordIds, containsAll(['l1', 'b']));
  });

  test('turning it off mid-plan downloads nothing more, cancels automatic '
      'downloads in flight and keeps finished ones', () async {
    final h = _Harness(
      initial: [_auto('done', day: 1), _auto('going', inProgress: true)],
    )..start();
    addTearDown(h.dispose);
    h.resolver.gate = Completer<void>();
    await h.listen(_chain[0]);
    await h.setEnabled(false);
    h.resolver.gate!.complete();
    await pumpEventQueue();
    expect(h.downloads.requests, isEmpty);
    expect(h.recordIds, {'done'});
    expect(h.container.read(autoDownloadControllerProvider), isEmpty);
  });

  test(
    'turning it on after the threshold plans for the class playing',
    () async {
      final h = _Harness(enabled: false)..start();
      addTearDown(h.dispose);
      await h.listen(_chain[0]);
      expect(h.downloads.requests, isEmpty);
      await h.setEnabled(true);
      expect(h.autoRequested, ['l1', 'l2', 'l3']);
    },
  );

  test(
    'a look-ahead class that vanished is not tried again this session',
    () async {
      final h = _Harness(lookAhead: 1)..start();
      addTearDown(h.dispose);
      await h.listen(_chain[0]);
      expect(h.autoRequested, ['l1', 'l2']);
      // l2's download failed (its record is gone).
      await h.downloads.cancel('l2');
      await h.listen(_chain[0].copyWith(id: 'l1'), ms: 0); // reload l1
      await h.listen(_chain[2]); // l3: next is l4
      await h.listen(_chain[0]); // l1 again: l2 skipped
      expect(h.downloads.requests.where((r) => r.id == 'l2'), hasLength(1));
    },
  );

  test('lowering keep-up-to removes the excess at once', () async {
    final h = _Harness(
      maxKept: 5,
      initial: [_auto('a', day: 1), _auto('b', day: 2), _auto('c', day: 3)],
    )..start();
    addTearDown(h.dispose);
    await h.container
        .read(appSettingsProvider.notifier)
        .setAutoDownloadMaxKept(2);
    await pumpEventQueue();
    expect(h.downloads.removedAuto, ['a']);
  });

  test(
    'turning Wi-Fi only off re-queues waiting automatic downloads',
    () async {
      final h = _Harness()..start();
      addTearDown(h.dispose);
      await h.container
          .read(appSettingsProvider.notifier)
          .setAutoDownloadWifiOnly(false);
      await pumpEventQueue();
      expect(h.downloads.requeued, [false]);
    },
  );

  test('after Remove automatic downloads, a later plan downloads the '
      'classes again', () async {
    final h = _Harness(lookAhead: 1)..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    expect(h.autoRequested, ['l1', 'l2']);
    await h.container.read(autoDownloadControllerProvider.notifier).removeAll();
    expect(h.recordIds, isEmpty);
    await h.listen(_chain[2]);
    await h.listen(_chain[0]);
    expect(h.autoRequested, ['l1', 'l2', 'l3', 'l4', 'l1', 'l2']);
  });

  test('Remove automatic downloads works with the feature off and keeps '
      "the user's", () async {
    final h = _Harness(
      enabled: false,
      initial: [
        _auto('a'),
        _auto('b', inProgress: true),
        _auto('mine').copyWith(isAuto: false),
      ],
    )..start();
    addTearDown(h.dispose);
    await h.container.read(autoDownloadControllerProvider.notifier).removeAll();
    expect(h.recordIds, {'mine'});
  });

  test('downloads waiting for Wi-Fi do not pile up past the limit', () async {
    final h = _Harness(lookAhead: 1, maxKept: 3)..start();
    addTearDown(h.dispose);
    // Nothing finishes (no Wi-Fi): each class heard queues more.
    await h.listen(_chain[0]); // l1, l2
    await h.listen(_chain[2]); // l3, l4
    await h.listen(_chain[4]); // l5, l6
    expect(
      h.downloads.records.where((r) => r.isAuto).length,
      lessThanOrEqualTo(3),
    );
    expect(h.recordIds, containsAll(['l5', 'l6']));
  });
}
