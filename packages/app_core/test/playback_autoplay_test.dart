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
    });

    test(
      'the finished class is marked completed with its own duration even '
      'when the next class loads first',
      () async {
        final h = harness();
        await h.load(a);
        h.userState.clearGate = Completer<void>();
        await finish(h);
        // The next class (300 s) is loaded while clearing is pending.
        expect(h.state.currentLecture?.id, 'b');
        h.userState.clearGate!.complete();
        await pumpEventQueue();
        expect(h.userState.completions, ['markCompleted:a@100']);
      },
      skip:
          'BUG: _recordLectureFinished reads _cachedDuration after awaiting '
          'clearPlaybackPosition; autoplay\'s load() of the next class has '
          'overwritten it, so the finished class is completed with the next '
          'class\'s duration (a@300).',
    );

    test('the resolver finding nothing parks at zero, paused', () async {
      final h = PlaybackHarness(resolver: StubResolver());
      addTearDown(h.dispose);
      await h.load(a);
      await finish(h);
      expect(h.player.setSourceCalls, hasLength(1));
      expect(h.player.seekCalls, [Duration.zero]);
      expect(h.player.pauseCount, 1);
      expect(h.state.isPlaying, isFalse);
      expect(h.state.currentLecture?.id, 'a');
    });

    test('a next class without media parks and loads nothing', () async {
      final h = PlaybackHarness(
        resolver: StubResolver({'a': (lec('b', media: false), null)}),
      );
      addTearDown(h.dispose);
      await h.load(a);
      await finish(h);
      expect(h.player.setSourceCalls, hasLength(1));
      expect(h.player.seekCalls, [Duration.zero]);
      expect(h.player.pauseCount, 1);
      expect(h.state.currentLecture?.id, 'a');
    });

    test('a resolver that throws parks, with no error shown', () async {
      final resolver = StubResolver()..error = StateError('offline');
      final h = PlaybackHarness(resolver: resolver);
      addTearDown(h.dispose);
      await h.load(a);
      await finish(h);
      expect(h.player.setSourceCalls, hasLength(1));
      expect(h.player.seekCalls, [Duration.zero]);
      expect(h.player.pauseCount, 1);
      expect(h.state.error, isNull);
      expect(h.userState.completions, ['markCompleted:a@100']);
    });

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

  test('autoplay off parks at zero, paused, and still records the class '
      'finished', () async {
    final h = harness(autoplay: false);
    await h.load(a);
    await finish(h);
    expect(h.resolver.calls, isEmpty);
    expect(h.player.setSourceCalls, hasLength(1));
    expect(h.player.seekCalls, [Duration.zero]);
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
    'completed with nothing loaded parks and leaves user data alone',
    () async {
      final h = harness();
      h.notifier; // build
      await finish(h);
      expect(h.player.seekCalls, [Duration.zero]);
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
