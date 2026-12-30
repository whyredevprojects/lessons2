import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

const _ten = Duration(minutes: 10);

/// Runs [body] with a harness playing class a, where b follows a, on a fake
/// clock; no timer may be left when it is disposed.
void _playing(
  void Function(FakeAsync async, PlaybackHarness h) body, {
  bool autoplay = true,
}) => fakeAsync((async) {
  final h = PlaybackHarness(
    autoplay: autoplay,
    resolver: StubResolver({'a': (lec('b'), null)}),
  );
  h.container.listen(playbackProvider, (_, _) {});
  unawaited(h.load(lec('a')));
  async.flushMicrotasks();
  h.player.emitPlaying(true);
  async.flushMicrotasks();
  body(async, h);
  h.dispose();
  expect(async.pendingTimers, isEmpty);
});

void main() {
  test('pauses at its time, keeping the class and its place', () {
    _playing((async, h) {
      h.notifier.sleepAfter(_ten);
      h.player.emitPosition(const Duration(seconds: 40));
      async.elapse(_ten - const Duration(seconds: 1));
      expect(h.player.isPlaying, isTrue);
      async.elapse(const Duration(seconds: 1));
      expect(h.player.isPlaying, isFalse);
      expect(h.state.sleepTimer, isNull);
      expect(h.state.currentLecture?.id, 'a');
      expect(h.state.position, const Duration(seconds: 40));

      // Play goes on, with no timer.
      h.notifier.play();
      async.elapse(const Duration(hours: 2));
      expect(h.player.isPlaying, isTrue);
    });
  });

  test('is replaced, extended, cancelled, and ended by stop', () {
    _playing((async, h) {
      h.notifier
        ..sleepAfter(_ten)
        ..sleepAfter(const Duration(minutes: 20))
        ..extendSleepTimer(_ten);
      expect((h.state.sleepTimer! as SleepAt).minutesLeft, 30);
      async.elapse(const Duration(minutes: 29, seconds: 30));
      expect((h.state.sleepTimer! as SleepAt).minutesLeft, 1);
      expect(h.player.isPlaying, isTrue);
      h.notifier.cancelSleepTimer();
      expect(h.state.sleepTimer, isNull);
      async.elapse(_ten);
      expect(h.player.isPlaying, isTrue);

      h.notifier.sleepAfter(_ten);
      h.notifier.stop();
      async.flushMicrotasks();
      expect(h.state.sleepTimer, isNull);
      expect(async.pendingTimers, isEmpty);
      h.notifier.sleepAfter(_ten);
      expect(h.state.sleepTimer, isNull, reason: 'nothing is loaded');
    });
  });

  test('a position tick past its time pauses, though the timer is late', () {
    // Timers stand still while the device sleeps: only the clock moves.
    var now = DateTime(2026);
    fakeAsync((async) {
      withClock(Clock(() => now), () {
        final h = PlaybackHarness();
        h.load(lec('a'));
        async.flushMicrotasks();
        h.player.emitPlaying(true);
        async.flushMicrotasks();
        h.notifier.sleepAfter(_ten);
        now = now.add(_ten);
        h.player.emitPosition(const Duration(seconds: 5));
        async.flushMicrotasks();
        expect(h.player.isPlaying, isFalse);
        h.dispose();
      });
    });
  });

  test('one that came due while paused does not pause what is played next', () {
    for (final fromLockScreen in [true, false]) {
      var now = DateTime(2026);
      fakeAsync((async) {
        withClock(Clock(() => now), () {
          final h = PlaybackHarness();
          h.load(lec('a'));
          async.flushMicrotasks();
          h.player.emitPlaying(true);
          async.flushMicrotasks();
          h.notifier.sleepAfter(_ten);
          h.notifier.pause();
          async.flushMicrotasks();
          now = now.add(const Duration(hours: 8));
          fromLockScreen ? h.player.emitPlaying(true) : h.notifier.play();
          async.flushMicrotasks();
          h.player.emitPosition(const Duration(seconds: 5));
          async.flushMicrotasks();
          expect(h.player.isPlaying, isTrue);
          expect(h.state.sleepTimer, isNull);
          h.dispose();
        });
      });
    }
  });

  test('a call that ends after its time resumes nothing', () {
    _playing((async, h) {
      h.notifier.sleepAfter(_ten);
      h.session.emitInterruption(AudioInterruption.begin);
      async.elapse(const Duration(minutes: 11));
      h.session.emitInterruption(AudioInterruption.endShouldResume);
      async.flushMicrotasks();
      expect(h.player.isPlaying, isFalse);
    });
  });

  test('a call that ends before its time resumes, and the timer goes on', () {
    _playing((async, h) {
      h.notifier.sleepAfter(_ten);
      h.session.emitInterruption(AudioInterruption.begin);
      async.elapse(const Duration(minutes: 5));
      h.session.emitInterruption(AudioInterruption.endShouldResume);
      async.flushMicrotasks();
      expect(h.player.isPlaying, isTrue);
      async.elapse(const Duration(minutes: 5));
      expect(h.player.isPlaying, isFalse);
    });
  });

  test('due while a class is opening: it opens paused', () {
    _playing((async, h) {
      h.notifier.sleepAfter(_ten);
      final gate = h.player.sourceGate = Completer<void>();
      final plays = h.player.playCount;
      h.load(lec('c'));
      async.elapse(_ten);
      gate.complete();
      async.flushMicrotasks();
      expect(h.player.playCount, plays);
      expect(h.state.currentLecture?.id, 'c');
      expect(h.state.isLoading, isFalse);
    });
  });

  test('play pressed after that, before it has opened, plays it', () {
    _playing((async, h) {
      h.notifier.sleepAfter(_ten);
      final gate = h.player.sourceGate = Completer<void>();
      h.load(lec('c'));
      async.elapse(_ten);
      h.notifier.play();
      async.flushMicrotasks();
      gate.complete();
      async.flushMicrotasks();
      expect(h.player.isPlaying, isTrue);
    });
  });

  group('when a class ends', () {
    void complete(FakeAsync async, PlaybackHarness h) {
      h.player.emitProcessingState(AudioProcessingState.completed);
      async.flushMicrotasks();
    }

    test('minutes go on into the next class', () {
      _playing((async, h) {
        h.notifier.sleepAfter(_ten);
        complete(async, h);
        expect(h.state.currentLecture?.id, 'b');
        expect(h.player.isPlaying, isTrue);
        async.elapse(_ten);
        expect(h.player.isPlaying, isFalse);
      });
    });

    test('minutes are over with playback, when nothing follows', () {
      _playing(autoplay: false, (async, h) {
        h.notifier.sleepAfter(_ten);
        complete(async, h);
        expect(h.state.sleepTimer, isNull);
      });
    });

    test('due while the next is looked up: the next opens paused', () {
      _playing((async, h) {
        h.notifier.sleepAfter(_ten);
        final gate = h.resolver.gate = Completer<void>();
        final plays = h.player.playCount;
        complete(async, h);
        async.elapse(_ten);
        gate.complete();
        async.flushMicrotasks();
        expect(h.state.currentLecture?.id, 'b');
        expect(h.player.playCount, plays);
        expect(h.player.isPlaying, isFalse);
      });
    });

    test('end of class: heard to its end, the next ready but paused', () {
      _playing((async, h) {
        h.notifier.sleepAtClassEnd();
        final plays = h.player.playCount;
        complete(async, h);
        expect(h.userState.completions, hasLength(1));
        expect(h.state.sleepTimer, isNull);
        expect(h.state.currentLecture?.id, 'b');
        expect(h.player.playCount, plays);
        expect(h.player.isPlaying, isFalse);
        expect(h.userState.recorded, hasLength(1), reason: 'b was not heard');

        // Once only: play goes on, and autoplay with it.
        h.resolver.next['b'] = (lec('c'), null);
        h.notifier.play();
        async.flushMicrotasks();
        complete(async, h);
        expect(h.state.currentLecture?.id, 'c');
        expect(h.player.isPlaying, isTrue);
      });
    });

    test('end of class follows the listener to another class', () {
      _playing((async, h) {
        h.notifier.sleepAtClassEnd();
        h.load(lec('c'));
        async.flushMicrotasks();
        expect(h.player.isPlaying, isTrue);
        expect(h.state.sleepTimer, isA<SleepAtClassEnd>());
        complete(async, h);
        expect(h.player.isPlaying, isFalse);
      });
    });
  });
}
