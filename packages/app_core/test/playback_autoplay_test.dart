import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

void main() {
  final a = lec('a');
  final b = lec('b', durationSeconds: 300);

  PlaybackHarness harness({bool autoplay = true}) {
    final h = PlaybackHarness(
      autoplay: autoplay,
      resolver: StubResolver({'a': (b, 's2')}),
    );
    addTearDown(h.dispose);
    return h;
  }

  Future<void> finish(PlaybackHarness h) async {
    h.player.emitProcessingState(AudioProcessingState.completed);
    await pumpEventQueue();
  }

  group('on completion with autoplay on', () {
    test('plays the next class from zero, ignoring its saved position, in '
        'the series the resolver gives', () async {
      final h = harness();
      h.userState.savePosition('b', const Duration(seconds: 42));
      await h.load(a, seriesId: 's1');
      h.player.emitPosition(const Duration(seconds: 99));
      await pumpEventQueue();
      await finish(h);

      expect(h.resolver.calls, [('a', 's1')]);
      expect(h.player.setSourceCalls.map((u) => u.path), ['/a.mp3', '/b.mp3']);
      expect(h.player.seekCalls, isNot(contains(const Duration(seconds: 42))));
      expect(h.player.playCount, 2);
      expect(h.state.currentLecture?.id, 'b');
      expect(h.state.seriesId, 's2');
      expect(h.state.isPlaying, isTrue);
      expect(h.userState.calls, contains('clearPlaybackPosition:a'));
      expect(h.userState.completions, ['markCompleted:a@100']);
      // Moving on to b does not save a's tail back over the cleared position.
      await pumpEventQueue();
      expect(h.userState.positions['a'], isNull);
    });

    test('the finished class is marked completed with its own duration even '
        'when the next class loads first', () async {
      final h = harness();
      await h.load(a);
      h.userState.clearGate = Completer<void>();
      await finish(h);
      // The next class (300 s) is loaded while clearing is pending.
      expect(h.state.currentLecture?.id, 'b');
      h.userState.clearGate!.complete();
      await pumpEventQueue();
      expect(h.userState.completions, ['markCompleted:a@100']);
    });

    test('the resolver finding nothing stops in place at the class\'s end, '
        'never back at its start', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      h.player.emitPosition(const Duration(seconds: 99));
      await pumpEventQueue();
      await finish(h);
      expect(h.player.setSourceCalls, hasLength(1));
      expect(h.player.seekCalls, isEmpty);
      expect(h.player.pauseCount, 1);
      expect(h.player.playCount, 1);
      expect(h.state.isPlaying, isFalse);
      expect(h.state.currentLecture?.id, 'a');
      // Where the player last said it was: its end, not back at zero.
      expect(h.state.position, const Duration(seconds: 99));
      // Pausing at the end saves nothing back over the cleared position:
      // the finished class is not set up to resume (or replay) anywhere.
      await pumpEventQueue();
      expect(h.userState.positions['a'], isNull);
      expect(h.userState.completions, ['markCompleted:a@100']);
    });

    test('pressing play after the end does nothing', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      h.player.emitPosition(const Duration(seconds: 99));
      await pumpEventQueue();
      await finish(h);
      await h.notifier.play();
      await pumpEventQueue();
      expect(h.player.seekCalls, isEmpty);
      expect(h.player.playCount, 1);
      expect(h.state.isPlaying, isFalse);
      expect(h.state.position, const Duration(seconds: 99));
      expect(h.userState.positions['a'], isNull);
    });

    test('seeking within a finished class lets play start again, and its '
        'position is then kept', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      await finish(h);
      await h.notifier.seek(const Duration(seconds: 20));
      await h.notifier.play();
      expect(h.player.seekCalls, [const Duration(seconds: 20)]);
      expect(h.player.playCount, 2);
      h.player.emitPosition(const Duration(seconds: 30));
      await pumpEventQueue();
      await h.notifier.pause();
      await pumpEventQueue();
      expect(h.userState.positions['a']?.position, const Duration(seconds: 30));
    });

    test('seeking back within a finished class plays from there, not from '
        'its start', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      await finish(h);
      await h.notifier.playFrom(const Duration(seconds: 40));
      expect(h.player.seekCalls, [const Duration(seconds: 40)]);
      expect(h.player.playCount, 2);
    });

    test('a class the listener loaded while "next" was looked up is not '
        'stopped', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      h.resolver.gate = Completer<void>();
      await finish(h);
      await h.load(b);
      h.resolver.gate!.complete();
      await pumpEventQueue();
      expect(h.state.currentLecture?.id, 'b');
      expect(h.player.pauseCount, 0);
      expect(h.state.isPlaying, isTrue);
    });

    test(
      'a next class without media stops in place and loads nothing',
      () async {
        final h = PlaybackHarness(
          resolver: StubResolver({'a': (lec('b', media: false), null)}),
        );
        addTearDown(h.dispose);
        await h.load(a);
        await finish(h);
        expect(h.player.setSourceCalls, hasLength(1));
        expect(h.player.seekCalls, isEmpty);
        expect(h.player.pauseCount, 1);
        expect(h.state.currentLecture?.id, 'a');
      },
    );

    test(
      'a resolver that throws stops in place, with no error shown',
      () async {
        final resolver = StubResolver()..error = StateError('offline');
        final h = PlaybackHarness(resolver: resolver);
        addTearDown(h.dispose);
        await h.load(a);
        await finish(h);
        expect(h.player.setSourceCalls, hasLength(1));
        expect(h.player.seekCalls, isEmpty);
        expect(h.player.pauseCount, 1);
        expect(h.state.error, isNull);
        expect(h.userState.completions, ['markCompleted:a@100']);
      },
    );

    test('completed twice while autoplay is in flight loads the next class '
        'and records completion once', () async {
      final h = harness();
      await h.load(a);
      h.resolver.gate = Completer<void>();
      h.player.emitProcessingState(AudioProcessingState.completed);
      await pumpEventQueue();
      h.player.emitProcessingState(AudioProcessingState.completed);
      await pumpEventQueue();
      h.resolver.gate!.complete();
      await pumpEventQueue();
      expect(h.resolver.calls, hasLength(1));
      expect(h.player.setSourceCalls.map((u) => u.path), ['/a.mp3', '/b.mp3']);
      expect(h.userState.completions, ['markCompleted:a@100']);
    });
  });

  test('autoplay off stops in place, paused, and still records the class '
      'finished', () async {
    final h = harness(autoplay: false);
    await h.load(a);
    await finish(h);
    expect(h.resolver.calls, isEmpty);
    expect(h.player.setSourceCalls, hasLength(1));
    expect(h.player.seekCalls, isEmpty);
    expect(h.player.pauseCount, 1);
    expect(h.state.isPlaying, isFalse);
    expect(
      h.userState.calls.where(
        (c) => c.startsWith('clear') || c.startsWith('mark'),
      ),
      ['clearPlaybackPosition:a', 'markCompleted:a@100'],
    );
  });

  test(
    'completed with nothing loaded pauses and leaves user data alone',
    () async {
      final h = harness();
      h.notifier; // build
      await finish(h);
      expect(h.player.seekCalls, isEmpty);
      expect(h.player.pauseCount, 1);
      expect(h.userState.calls, isEmpty);
      expect(h.resolver.calls, isEmpty);
    },
  );

  test('AutoplayNextNotifier.toggle flips the stored setting and follows '
      'it', () async {
    final h = harness();
    expect(h.container.read(autoplayNextProvider), isTrue);
    await h.container.read(autoplayNextProvider.notifier).toggle();
    await pumpEventQueue();
    expect(h.userState.current.autoplayNext, isFalse);
    expect(h.container.read(autoplayNextProvider), isFalse);
    await h.container.read(autoplayNextProvider.notifier).toggle();
    await pumpEventQueue();
    expect(h.userState.current.autoplayNext, isTrue);
    expect(h.container.read(autoplayNextProvider), isTrue);
  });
}
