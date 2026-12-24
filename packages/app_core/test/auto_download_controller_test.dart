import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

  /// findNext throws after these classes.
  final failAfter = <String>{};

  /// "Next" for these classes, instead of the chain's.
  final next = <String, Lecture?>{};

  @override
  Future<(Lecture, String?)?> findNext(
    Lecture finished, {
    String? seriesId,
  }) async {
    calls.add((finished.id, seriesId));
    if (gate != null) await gate!.future;
    if (failAfter.contains(finished.id)) throw StateError('catalog failed');
    if (next.containsKey(finished.id)) {
      final n = next[finished.id];
      return n == null ? null : (n, seriesId);
    }
    final i = _chain.indexWhere((l) => l.id == finished.id);
    if (i < 0 || i + 1 >= _chain.length) return null;
    return (_chain[i + 1], seriesId);
  }
}

/// The shared user state, with reading completions holdable and failable.
class _UserState extends FakeUserStateDataSource {
  _UserState(AppSettings settings) : super(settings: settings);

  /// While set, getCompletions waits for it.
  Completer<void>? completionsGate;

  /// While set, getCompletions throws it.
  Object? completionsError;
  int completionsCalls = 0;

  @override
  Future<List<CompletionItem>> getCompletions() async {
    completionsCalls++;
    if (completionsError != null) throw completionsError!;
    if (completionsGate != null) await completionsGate!.future;
    return super.getCompletions();
  }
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
    bool wifiOnly = true,
    bool supported = true,
    List<DownloadedLecture> initial = const [],
    FakeDownloadService? downloads,
    DownloadService? service,
    AlternateAudio? alternateAudio,
  }) : downloads = downloads ?? FakeDownloadService(initial: initial),
       userState = _UserState(
         AppSettings(
           autoDownload: enabled,
           autoDownloadLookAhead: lookAhead,
           autoDownloadMaxKept: maxKept,
           autoDownloadWifiOnly: wifiOnly,
         ),
       ) {
    for (final r in initial) {
      if (downloads != null) downloads.put(r);
    }
    container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(userState),
        downloadServiceProvider.overrideWithValue(service ?? this.downloads),
        allDownloadsProvider.overrideWith((ref) => this.downloads.watchAll()),
        nextLectureResolverProvider.overrideWithValue(resolver),
        autoDownloadThresholdProvider.overrideWithValue(
          const Duration(seconds: 1),
        ),
        downloadsSupportedProvider.overrideWithValue(supported),
        if (alternateAudio != null)
          alternateAudioProvider.overrideWithValue(alternateAudio),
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
    await playback.load(lecture, seriesId: seriesId);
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

  test('another audio version chosen: downloads the class and the next N '
      'again in it', () async {
    Lecture both(String id) => _lec(id).copyWith(
      representations: [
        ..._lec(id).representations,
        MediaRepresentation(
          id: '${id}_c',
          url: 'https://x/$id-clean.mp3',
          type: 'audio',
          version: 'clean',
        ),
      ],
    );
    final h = _Harness(
      lookAhead: 1,
      alternateAudio: const AlternateAudio(
        id: 'clean',
        title: '',
        description: '',
        offer: '',
        active: '',
      ),
    )..start();
    addTearDown(h.dispose);
    h.downloads.audioVersion = () =>
        h.container.read(preferredAudioVersionProvider);
    h.resolver.next['l1'] = both('l2');
    await h.listen(both('l1'));
    expect(h.downloads.records.map((r) => r.audioVersion), [null, null]);

    await h.container
        .read(appSettingsProvider.notifier)
        .setAudioVersion('clean');
    await pumpEventQueue();
    expect(h.recordIds, {'l1', 'l2'});
    expect(h.downloads.records.map((r) => r.audioVersion), ['clean', 'clean']);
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
    h.userState.completionItems = [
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
    await h.playback.load(_chain[0], startPlaying: false);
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

  _failureAndLifecycleTests();
}

/// Fails [download] for the ids in [failFor] (after recording the call).
class _FailingDownloads extends FakeDownloadService {
  final failFor = <String>{};

  @override
  Future<void> download(
    Lecture lecture, {
    bool auto = false,
    bool wifiOnly = false,
  }) async {
    if (failFor.contains(lecture.id)) {
      downloaded.add(lecture.id);
      requests.add((id: lecture.id, auto: auto, wifiOnly: wifiOnly));
      throw StateError('download failed');
    }
    return super.download(lecture, auto: auto, wifiOnly: wifiOnly);
  }
}

/// Answers only what playback needs (no record, no file); anything else is a test
/// failure: the controller must not use the service.
class _UntouchableDownloads implements DownloadService {
  final touched = <Symbol>[];

  @override
  Future<Uri?> localUri(String lectureId) async => null;

  @override
  DownloadedLecture? record(String lectureId) => null;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    touched.add(invocation.memberName);
    throw StateError('download service used: ${invocation.memberName}');
  }
}

void _failureAndLifecycleTests() {
  group('failures', () {
    test(
      'a resolver that fails mid-walk still downloads what was found',
      () async {
        final h = _Harness(lookAhead: 3)..start();
        addTearDown(h.dispose);
        h.resolver.failAfter.add('l2');
        await h.listen(_chain[0]);
        expect(h.autoRequested, ['l1', 'l2']);
      },
    );

    test('the walk stops at a class without media', () async {
      final h = _Harness(lookAhead: 3)..start();
      addTearDown(h.dispose);
      h.resolver.next['l1'] = _lec('nomedia').copyWith(representations: []);
      await h.listen(_chain[0]);
      expect(h.autoRequested, ['l1']);
    });

    test('the walk stops when "next" cycles back', () async {
      final h = _Harness(lookAhead: 5)..start();
      addTearDown(h.dispose);
      h.resolver.next['l2'] = _chain[0];
      await h.listen(_chain[0]);
      expect(h.autoRequested, ['l1', 'l2']);
      expect(h.resolver.calls, [('l1', null), ('l2', null)]);
    });

    test('a failed download does not stop later plans', () async {
      final downloads = _FailingDownloads()..failFor.add('l1');
      final h = _Harness(lookAhead: 1, downloads: downloads)..start();
      addTearDown(h.dispose);
      await h.listen(_chain[0]);
      expect(h.autoRequested, ['l1']); // the plan stopped at the failure
      await h.listen(_chain[2]);
      expect(h.autoRequested, ['l1', 'l3', 'l4']);
    });

    test('failing to read completions does not stop later plans', () async {
      final h = _Harness(lookAhead: 1)..start();
      addTearDown(h.dispose);
      h.userState.completionsError = StateError('storage');
      await h.listen(_chain[0]);
      expect(h.downloads.requests, isEmpty);
      h.userState.completionsError = null;
      await h.listen(_chain[2]);
      expect(h.autoRequested, ['l3', 'l4']);
    });
  });

  test('an automatic download already in the window is touched, not counted '
      'as incoming', () async {
    final h = _Harness(
      maxKept: 4,
      initial: [_auto('x', day: 1), _auto('l2', day: 2)],
    )..start();
    addTearDown(h.dispose);
    h.downloads.now = DateTime(2026, 3, 3);
    await h.listen(_chain[0]);
    // 2 kept + 2 incoming (l1, l3) fit in 4: nothing removed.
    expect(h.downloads.removedAuto, isEmpty);
    expect(h.recordIds, {'x', 'l1', 'l2', 'l3'});
    final l2 = h.downloads.records.firstWhere((r) => r.lectureId == 'l2');
    expect(l2.lastUsedAt, DateTime(2026, 3, 3));
    expect(l2.taskId, isNull); // still the finished file
  });

  test('with Wi-Fi only off, plans download on any network', () async {
    final h = _Harness(wifiOnly: false)..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    expect(h.autoRequested, ['l1', 'l2', 'l3']);
    expect(h.downloads.requests.every((r) => !r.wifiOnly), isTrue);
  });

  test('where downloads are not supported it does nothing and never uses '
      'the download service', () async {
    final service = _UntouchableDownloads();
    final h = _Harness(
      supported: false,
      service: service,
      maxKept: 2,
      initial: [_auto('a'), _auto('b'), _auto('c')],
    )..start();
    addTearDown(h.dispose);
    await h.listen(_chain[0]);
    await h.container
        .read(appSettingsProvider.notifier)
        .setAutoDownloadMaxKept(2);
    await h.container
        .read(appSettingsProvider.notifier)
        .setAutoDownloadWifiOnly(false);
    await pumpEventQueue();
    expect(h.container.read(autoDownloadControllerProvider), isEmpty);
    expect(service.touched, isEmpty);
    expect(h.userState.completionsCalls, 0);
  });

  group('keep-up-to', () {
    test('raising it removes nothing', () async {
      final h = _Harness(
        maxKept: 3,
        initial: [_auto('a', day: 1), _auto('b', day: 2), _auto('c', day: 3)],
      )..start();
      addTearDown(h.dispose);
      await pumpEventQueue();
      final calls = h.userState.completionsCalls;
      await h.container
          .read(appSettingsProvider.notifier)
          .setAutoDownloadMaxKept(5);
      await pumpEventQueue();
      expect(h.downloads.removedAuto, isEmpty);
      expect(h.userState.completionsCalls, calls);
    });

    test('lowering it while off removes nothing', () async {
      final h = _Harness(
        enabled: false,
        maxKept: 5,
        initial: [_auto('a', day: 1), _auto('b', day: 2), _auto('c', day: 3)],
      )..start();
      addTearDown(h.dispose);
      await h.container
          .read(appSettingsProvider.notifier)
          .setAutoDownloadMaxKept(2);
      await pumpEventQueue();
      expect(h.downloads.removedAuto, isEmpty);
      expect(h.recordIds, {'a', 'b', 'c'});
    });
  });

  test(
    'off then quickly on: the cancel from turning it off does not run',
    () async {
      final h = _Harness(initial: [_auto('going', inProgress: true)]);
      addTearDown(h.dispose);
      // Hold the queue at the startup removal.
      h.userState.completionsGate = Completer<void>();
      h.start();
      await pumpEventQueue();
      await h.setEnabled(false);
      await h.setEnabled(true);
      await h.listen(_chain[0]);
      h.userState.completionsGate!.complete();
      await pumpEventQueue();
      expect(h.downloads.removedAuto, isEmpty);
      expect(h.recordIds, containsAll(['going', 'l1', 'l2', 'l3']));
      expect(h.autoRequested, ['l1', 'l2', 'l3']);
    },
  );

  test(
    'disposed while a plan waits on the resolver: nothing more happens',
    () async {
      final h = _Harness()..start();
      h.resolver.gate = Completer<void>();
      await h.listen(_chain[0]);
      expect(h.resolver.calls, isNotEmpty);
      h.dispose();
      h.resolver.gate!.complete();
      await pumpEventQueue();
      expect(h.downloads.requests, isEmpty);
      expect(h.downloads.removedAuto, isEmpty);
    },
  );

  test('the playing class and those due next are kept during a plan even '
      'when they are the oldest automatic downloads', () async {
    final h = _Harness(
      maxKept: 4,
      initial: [
        _auto('l1', day: 1),
        _auto('l2', day: 2),
        _auto('x', day: 5),
        _auto('y', day: 6),
      ],
    );
    addTearDown(h.dispose);
    h.start();
    await pumpEventQueue();
    expect(h.downloads.removedAuto, isEmpty); // 4 fit in 4 at startup
    await h.listen(_chain[0]);
    // l3 comes in: one must go, and l1 and l2 (the oldest) are protected.
    expect(h.downloads.removedAuto, ['x']);
    expect(h.recordIds, containsAll(['l1', 'l2', 'l3']));
  });
}
