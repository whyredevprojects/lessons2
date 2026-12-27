import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

void main() {
  final a = lec('a');
  final b = lec('b');

  PlaybackHarness harness({StubCatalog? catalog}) {
    final h = PlaybackHarness(catalog: catalog);
    addTearDown(h.dispose);
    return h;
  }

  group('resuming at the saved position', () {
    Future<List<Duration>> seeksFor(
      Duration position, {
      Duration duration = const Duration(seconds: 100),
    }) async {
      final h = harness();
      h.userState.savePosition('a', position, duration: duration);
      await h.load(a);
      return h.player.seekCalls;
    }

    test('seeks to a saved position', () async {
      expect(await seeksFor(const Duration(seconds: 42)), [
        const Duration(seconds: 42),
      ]);
    });

    test('starts at zero when less than 2 s were left', () async {
      expect(await seeksFor(const Duration(milliseconds: 98100)), isEmpty);
    });

    test('resumes when exactly 2 s are left', () async {
      expect(await seeksFor(const Duration(seconds: 98)), [
        const Duration(seconds: 98),
      ]);
    });

    test('a saved position of zero does not seek', () async {
      expect(await seeksFor(Duration.zero), isEmpty);
    });

    test('a record without a duration (legacy) resumes', () async {
      expect(
        await seeksFor(const Duration(seconds: 42), duration: Duration.zero),
        [const Duration(seconds: 42)],
      );
    });

    test('startAt wins over the saved position', () async {
      final h = harness();
      h.userState.savePosition('a', const Duration(seconds: 42));
      await h.load(a, startAt: const Duration(seconds: 10));
      expect(h.player.seekCalls, [const Duration(seconds: 10)]);
    });

    test('startAt zero ignores the saved position', () async {
      final h = harness();
      h.userState.savePosition('a', const Duration(seconds: 42));
      await h.load(a, startAt: Duration.zero);
      expect(h.player.seekCalls, [Duration.zero]);
      expect(h.player.playCount, 1);
    });
  });

  group('load', () {
    test('startPlaying false leaves the session, the player and recents '
        'alone; play() later activates the session and records it', () async {
      final h = harness();
      await h.load(a, startPlaying: false);
      expect(h.session.active, isEmpty);
      expect(h.player.playCount, 0);
      expect(h.userState.recorded, isEmpty);
      expect(h.state.isLoading, isFalse);
      expect(h.state.currentLecture?.id, 'a');

      await h.notifier.play();
      expect(h.session.active, [true]);
      expect(h.player.playCount, 1);
      await h.notifier.pause();
      await h.notifier.play();
      expect(h.userState.recorded, [
        'recordRecent:${const UserTarget.lecture('a').key}',
      ], reason: 'once, not on every play');
    });

    test('play() while a paused load is still opening records it', () async {
      final h = harness();
      h.player.sourceGate = Completer<void>();
      final loading = h.load(a, startPlaying: false);
      await pumpEventQueue();
      await h.notifier.play();
      expect(h.userState.recorded, isEmpty, reason: 'it may not open');
      h.player.sourceGate!.complete();
      await loading;
      expect(h.userState.recorded, [
        'recordRecent:${const UserTarget.lecture('a').key}',
      ]);
    });

    test('a successful start records a recent', () async {
      final h = harness();
      await h.load(a);
      expect(h.session.active, [true]);
      expect(h.userState.recorded, [
        'recordRecent:${const UserTarget.lecture('a').key}',
      ]);
    });

    test('a stream that fails sets the error, records no recent and '
        'forgets nothing', () async {
      final h = harness();
      h.player.failSource = (_) => true;
      await h.load(a);
      expect(h.state.error, isNotNull);
      expect(h.state.isLoading, isFalse);
      expect(h.player.playCount, 0);
      expect(h.userState.recorded, isEmpty);
      expect(h.downloads.forgotten, isEmpty);
    });

    test('a new load clears the previous error', () async {
      final h = harness();
      h.player.failSource = (_) => true;
      await h.load(a);
      expect(h.state.error, isNotNull);
      h.player.failSource = (_) => false;
      await h.load(b);
      expect(h.state.error, isNull);
      expect(h.state.currentLecture?.id, 'b');
    });
  });

  group('player events', () {
    test('an errorStream event sets the error and ends loading', () async {
      final h = harness();
      await h.load(a);
      h.player.emitProcessingState(AudioProcessingState.buffering);
      await pumpEventQueue();
      expect(h.state.isLoading, isTrue);
      h.player.emitError(StateError('network'));
      await pumpEventQueue();
      expect(h.state.error, isNotNull);
      expect(h.state.isLoading, isFalse);
    });

    test('loading and buffering mean loading; ready and idle do not', () async {
      final h = harness();
      h.notifier;
      for (final (s, loading) in [
        (AudioProcessingState.loading, true),
        (AudioProcessingState.ready, false),
        (AudioProcessingState.buffering, true),
        (AudioProcessingState.idle, false),
      ]) {
        h.player.emitProcessingState(s);
        await pumpEventQueue();
        expect(h.state.isLoading, loading, reason: '$s');
      }
    });
  });

  test(
    'stop() during a load: the load neither seeks nor plays, the state '
    'is reset, the session released, and the saved position is kept '
    '(a tick from before the start is in place is not the class\'s)',
    () async {
      final h = harness();
      h.userState.savePosition('a', const Duration(seconds: 42));
      h.player.sourceGate = Completer<void>();
      final loading = h.load(a);
      await pumpEventQueue();
      expect(h.player.setSourceCalls, hasLength(1));
      h.player.emitPosition(const Duration(seconds: 30));
      await pumpEventQueue();
      expect(h.state.position, Duration.zero);

      await h.notifier.stop();
      expect(h.userState.saves.where((s) => s.id == 'a'), isEmpty);

      h.player.sourceGate!.complete();
      await loading;
      await pumpEventQueue();
      expect(h.player.seekCalls, isEmpty);
      expect(h.player.playCount, 0);
      expect(h.state, const PlaybackState());
      expect(h.session.active, [true, false]);
    },
  );

  test(
    'switching classes while one plays: the outgoing class keeps where it '
    'got to, and its ticks during the switch are not the new class\'s',
    () async {
      final h = harness();
      await h.load(a);
      h.player.emitPosition(const Duration(seconds: 1));
      h.player.emitPosition(const Duration(seconds: 3)); // within 5 s: unsaved
      await pumpEventQueue();
      h.player.sourceGate = Completer<void>();
      final loading = h.load(b);
      await pumpEventQueue();
      // The switch saved a where it was, and shows b at its start.
      expect(h.userState.saves.last.id, 'a');
      expect(h.userState.saves.last.position, const Duration(seconds: 3));
      expect(h.state.position, Duration.zero);
      // The old source ticks on while b's opens: ignored.
      h.player.emitPosition(const Duration(seconds: 4));
      await pumpEventQueue();
      expect(h.state.position, Duration.zero);
      h.player.sourceGate!.complete();
      await loading;
      expect(h.userState.saves.where((s) => s.id == 'b'), isEmpty);
      expect(h.player.seekCalls, isEmpty);
      // Once b is under way, its ticks count.
      h.player.emitPosition(const Duration(seconds: 2));
      await pumpEventQueue();
      expect(h.state.position, const Duration(seconds: 2));
    },
  );

  group('saving the position', () {
    test('the first position saves; more within 5 s do not; a pause saves '
        'at once', () async {
      final h = harness();
      await h.load(a);
      for (final s in [1, 2, 3, 4]) {
        h.player.emitPosition(Duration(seconds: s));
      }
      await pumpEventQueue();
      expect(h.userState.saves.map((s) => s.position), [
        const Duration(seconds: 1),
      ]);
      expect(h.userState.saves.single.duration, const Duration(seconds: 100));

      h.player.emitPlaying(false);
      await pumpEventQueue();
      expect(h.userState.saves.map((s) => s.position), [
        const Duration(seconds: 1),
        const Duration(seconds: 4),
      ]);
    });

    test('a zero position is never saved', () async {
      final h = harness();
      await h.load(a);
      h.player.emitPosition(Duration.zero);
      h.player.emitPlaying(false);
      await pumpEventQueue();
      expect(h.userState.saves, isEmpty);
    });

    test('disposing saves the current position', () async {
      final h = PlaybackHarness();
      await h.load(a);
      h.player.emitPosition(const Duration(seconds: 7));
      await pumpEventQueue();
      final before = h.userState.saves.length;
      h.dispose();
      expect(h.userState.saves.length, before + 1);
      expect(h.userState.saves.last.position, const Duration(seconds: 7));
    });
  });

  group('transport', () {
    Future<PlaybackHarness> at(Duration position) async {
      final h = harness();
      await h.load(a);
      h.player.emitPosition(position);
      await pumpEventQueue();
      h.player.seekCalls.clear();
      return h;
    }

    test('skipForward moves 10 s, clamped to the end', () async {
      var h = await at(const Duration(seconds: 50));
      await h.notifier.skipForward();
      expect(h.player.seekCalls, [const Duration(seconds: 60)]);
      h = await at(const Duration(seconds: 95));
      await h.notifier.skipForward();
      expect(h.player.seekCalls, [const Duration(seconds: 100)]);
    });

    test('skipBackward moves 10 s, clamped to zero', () async {
      var h = await at(const Duration(seconds: 50));
      await h.notifier.skipBackward();
      expect(h.player.seekCalls, [const Duration(seconds: 40)]);
      h = await at(const Duration(seconds: 3));
      await h.notifier.skipBackward();
      expect(h.player.seekCalls, [Duration.zero]);
    });

    test('playFrom while paused seeks, then plays', () async {
      final h = harness();
      await h.load(a, startPlaying: false);
      await pumpEventQueue();
      expect(h.state.isPlaying, isFalse);
      await h.notifier.playFrom(const Duration(seconds: 30));
      expect(h.player.seekCalls, [const Duration(seconds: 30)]);
      expect(h.player.playCount, 1);
      expect(h.player.isPlaying, isTrue);
    });

    test('playFrom while playing only seeks', () async {
      final h = await at(const Duration(seconds: 50));
      expect(h.state.isPlaying, isTrue);
      final plays = h.player.playCount;
      await h.notifier.playFrom(const Duration(seconds: 20));
      expect(h.player.seekCalls, [const Duration(seconds: 20)]);
      expect(h.player.playCount, plays);
    });

    test('setSpeed sets the player and the state', () async {
      final h = harness();
      await h.notifier.setSpeed(1.5);
      expect(h.player.setSpeedCalls, [1.5]);
      expect(h.state.speed, 1.5);
    });
  });

  group('skipTarget', () {
    const s = Duration(seconds: 1);
    test('moves by the delta inside the class', () {
      expect(skipTarget(s * 50, s * 10, s * 100), s * 60);
      expect(skipTarget(s * 50, s * -10, s * 100), s * 40);
    });

    test('clamps to the end and to zero', () {
      expect(skipTarget(s * 95, s * 10, s * 100), s * 100);
      expect(skipTarget(s * 3, s * -10, s * 100), Duration.zero);
    });

    test('lands exactly on the bounds', () {
      expect(skipTarget(s * 90, s * 10, s * 100), s * 100);
      expect(skipTarget(s * 10, s * -10, s * 100), Duration.zero);
    });

    test('a non-positive total sets no end', () {
      expect(skipTarget(s * 50, s * 10, Duration.zero), s * 60);
      expect(skipTarget(s * 50, s * 10, s * -1), s * 60);
      expect(skipTarget(s * 5, s * -10, Duration.zero), Duration.zero);
    });
  });

  group('savedDisplayDuration', () {
    PlaybackPositionItem saved(Duration duration) => PlaybackPositionItem(
      lectureId: 'a',
      position: const Duration(seconds: 5),
      duration: duration,
      updatedAt: DateTime(2026),
    );
    final lecture = a.copyWith(durationSeconds: 600.4);

    test('the saved length when there is one', () {
      expect(
        savedDisplayDuration(saved(const Duration(seconds: 100)), lecture),
        const Duration(seconds: 100),
      );
    });

    test('else the catalog length, rounded', () {
      expect(
        savedDisplayDuration(saved(Duration.zero), lecture),
        const Duration(seconds: 600),
      );
      expect(savedDisplayDuration(null, lecture), const Duration(seconds: 600));
    });
  });

  group('a class that is not loaded', () {
    test('seek saves the position and leaves the player alone', () async {
      final h = harness();
      await h.container
          .read(savedPositionsProvider)
          .seek(
            'b',
            const Duration(seconds: 30),
            duration: const Duration(seconds: 200),
          );
      expect(h.userState.saves, [
        (
          id: 'b',
          position: const Duration(seconds: 30),
          duration: const Duration(seconds: 200),
        ),
      ]);
      expect(h.player.seekCalls, isEmpty);
      expect(h.state.currentLecture, isNull);
    });

    test('skip saves the clamped target with the total', () async {
      final h = harness();
      const total = Duration(seconds: 100);
      await h.container
          .read(savedPositionsProvider)
          .skip(
            'b',
            from: const Duration(seconds: 50),
            delta: const Duration(seconds: 10),
            total: total,
          );
      await h.container
          .read(savedPositionsProvider)
          .skip(
            'b',
            from: const Duration(seconds: 95),
            delta: const Duration(seconds: 10),
            total: total,
          );
      await h.container
          .read(savedPositionsProvider)
          .skip(
            'b',
            from: const Duration(seconds: 4),
            delta: const Duration(seconds: -10),
            total: total,
          );
      expect(
        [for (final save in h.userState.saves) save.position.inSeconds],
        [60, 100, 0],
      );
      expect(h.userState.saves.every((save) => save.duration == total), isTrue);
      expect(h.player.seekCalls, isEmpty);
    });
  });

  group('audio session events', () {
    Future<PlaybackHarness> playing() async {
      final h = harness();
      await h.load(a);
      await pumpEventQueue();
      expect(h.player.isPlaying, isTrue);
      return h;
    }

    Future<void> interrupt(PlaybackHarness h, AudioInterruption i) async {
      h.session.emitInterruption(i);
      await pumpEventQueue();
    }

    test('an interruption pauses playback', () async {
      final h = await playing();
      await interrupt(h, AudioInterruption.begin);
      expect(h.player.pauseCount, 1);
    });

    test('an interruption while paused does not pause again', () async {
      final h = await playing();
      await h.notifier.pause();
      await interrupt(h, AudioInterruption.begin);
      expect(h.player.pauseCount, 1);
    });

    test('an interruption that ends with resume plays again', () async {
      final h = await playing();
      await interrupt(h, AudioInterruption.begin);
      h.session.active.clear();
      await interrupt(h, AudioInterruption.endShouldResume);
      expect(h.player.playCount, 2);
      expect(h.session.active, [true]);
    });

    test('an interruption that ends without resume does nothing', () async {
      final h = await playing();
      await interrupt(h, AudioInterruption.begin);
      await interrupt(h, AudioInterruption.endShouldNotResume);
      expect(h.player.playCount, 1);
      expect(h.player.isPlaying, isFalse);
    });

    test('an interruption while the listener has paused does not start '
        'playback when it ends', () async {
      final h = await playing();
      await h.notifier.pause();
      await interrupt(h, AudioInterruption.begin);
      await interrupt(h, AudioInterruption.endShouldResume);
      expect(h.player.playCount, 1);
      expect(h.player.isPlaying, isFalse);
    });

    test(
      'pausing during an interruption keeps playback paused when it ends',
      () async {
        final h = await playing();
        await interrupt(h, AudioInterruption.begin);
        await h.notifier.pause();
        await interrupt(h, AudioInterruption.endShouldResume);
        expect(h.player.playCount, 1);
        expect(h.player.isPlaying, isFalse);
      },
    );

    test(
      'an interruption that ends without resume forgets the pause',
      () async {
        final h = await playing();
        await interrupt(h, AudioInterruption.begin);
        await interrupt(h, AudioInterruption.endShouldNotResume);
        await interrupt(h, AudioInterruption.endShouldResume);
        expect(h.player.playCount, 1);
      },
    );

    test('headphones unplugged (becoming noisy) pauses', () async {
      final h = await playing();
      h.session.emitBecomingNoisy();
      await pumpEventQueue();
      expect(h.player.pauseCount, 1);
    });
  });

  group('restoreLast', () {
    RecentItem recent(String id) => RecentItem(
      targetKey: 'lecture:$id',
      title: id,
      playedAt: DateTime(2026),
    );

    PlaybackHarness restorable(StubCatalog catalog) {
      final h = harness(catalog: catalog);
      h.userState.recents = [recent('last')];
      h.userState.savePosition('last', const Duration(seconds: 42));
      return h;
    }

    test('a class missing from the catalog leaves the player empty, with '
        'no error', () async {
      final h = restorable(StubCatalog());
      await h.notifier.restoreLast();
      expect(h.state, const PlaybackState());
      expect(h.player.setSourceCalls, isEmpty);
    });

    test('a class without media is not restored', () async {
      final h = restorable(StubCatalog({'last': lec('last', media: false)}));
      await h.notifier.restoreLast();
      expect(h.state.currentLecture, isNull);
      expect(h.player.setSourceCalls, isEmpty);
    });

    test(
      'a class the listener starts while restoring is not replaced',
      () async {
        final catalog = StubCatalog({'last': lec('last')})
          ..gate = Completer<void>();
        final h = restorable(catalog);
        final restoring = h.notifier.restoreLast();
        await pumpEventQueue();
        await h.load(b);
        catalog.gate!.complete();
        await restoring;
        expect(h.state.currentLecture?.id, 'b');
        expect(h.player.setSourceCalls, hasLength(1));
        expect(h.player.isPlaying, isTrue);
      },
    );
  });
}
