import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

/// Which version of a class's audio plays, and changing it.

const _alternate = AlternateAudio(
  id: 'clean',
  title: 'Clean sound',
  description: '',
  offer: '',
  active: '',
);

Lecture _both(String id) => Lecture(
  id: id,
  title: id,
  durationSeconds: 100,
  representations: [
    MediaRepresentation(id: '${id}_o', url: 'https://x/$id.mp3', type: 'audio'),
    MediaRepresentation(
      id: '${id}_c',
      url: 'https://x/$id-clean.mp3',
      type: 'audio',
      version: 'clean',
    ),
  ],
);

void main() {
  final a = _both('a');
  final original = Uri.parse('https://x/a.mp3');
  final clean = Uri.parse('https://x/a-clean.mp3');

  PlaybackHarness harness({AlternateAudio? alternate = _alternate}) {
    final h = PlaybackHarness(alternateAudio: alternate);
    addTearDown(h.dispose);
    // As in an app (PlaybackErrorListener at its root): a provider nothing
    // listens to is paused, and hears of no change.
    h.container.listen(playbackProvider, (_, _) {});
    return h;
  }

  Future<void> prefer(PlaybackHarness h, String? version) async {
    // The settings are being watched by the time anyone changes one.
    h.container.read(appSettingsProvider);
    await pumpEventQueue();
    await h.container
        .read(appSettingsProvider.notifier)
        .setAudioVersion(version);
    await pumpEventQueue();
  }

  /// Loads [a], playing, and moves it to [seconds].
  Future<void> playTo(PlaybackHarness h, int seconds) async {
    await h.load(a);
    h.player.emitPlaying(true);
    h.player.emitPosition(Duration(seconds: seconds));
    await pumpEventQueue();
  }

  /// [a] downloaded in the version preferred now.
  Future<void> download(PlaybackHarness h, {bool auto = false}) async {
    h.downloads.audioVersion = () =>
        h.container.read(preferredAudioVersionProvider);
    await h.downloads.download(a, auto: auto);
    h.downloads.finish('a');
  }

  test('the original plays until the listener prefers the other', () async {
    final h = harness();
    await h.load(a);
    expect(h.player.setSourceCalls, [original]);
    expect(h.state.audioVersion, isNull);
  });

  test('a saved preference picks the file; a class without that version '
      'plays its original', () async {
    final h = harness();
    await prefer(h, 'clean');
    await h.load(a);
    expect(h.player.setSourceCalls, [clean]);
    expect(h.state.audioVersion, 'clean');
    await h.load(lec('b'));
    expect(h.player.setSourceCalls.last, Uri.parse('https://x/b.mp3'));
    expect(h.state.audioVersion, isNull);
  });

  test('an app that offers no other version ignores a saved one', () async {
    final h = harness(alternate: null);
    await prefer(h, 'clean');
    await h.load(a);
    expect(h.player.setSourceCalls, [original]);
  });

  test('changing it while playing goes on from the same place', () async {
    final h = harness();
    await playTo(h, 42);
    final plays = h.player.playCount;
    h.player.sourceGate = Completer<void>();
    await prefer(h, 'clean');
    // Meanwhile it still shows where the class is, not its start.
    expect(h.state.position, const Duration(seconds: 42));
    h.player.sourceGate!.complete();
    await pumpEventQueue();
    expect(h.player.setSourceCalls, [original, clean]);
    expect(h.player.seekCalls, [const Duration(seconds: 42)]);
    expect(h.player.playCount, plays + 1);
    expect(h.state.audioVersion, 'clean');

    await prefer(h, null);
    expect(h.player.setSourceCalls.last, original);
    expect(h.player.seekCalls.last, const Duration(seconds: 42));
  });

  test('changing it while paused stays paused', () async {
    final h = harness();
    await playTo(h, 42);
    h.player.emitPlaying(false);
    await pumpEventQueue();
    final plays = h.player.playCount;
    await prefer(h, 'clean');
    expect(h.player.setSourceCalls, [original, clean]);
    expect(h.player.playCount, plays);
  });

  test('changing it while a class is still opening keeps its start', () async {
    final h = harness();
    h.player.sourceGate = Completer<void>();
    unawaited(h.load(a, startAt: const Duration(seconds: 30)));
    await pumpEventQueue();
    await prefer(h, 'clean');
    h.player.sourceGate!.complete();
    await pumpEventQueue();
    expect(h.player.setSourceCalls, [original, clean]);
    expect(h.player.seekCalls, [const Duration(seconds: 30)]);
    expect(h.player.playCount, 1);
  });

  test('a class without the version is not opened again', () async {
    final h = harness();
    await h.load(lec('b'));
    await prefer(h, 'clean');
    expect(h.player.setSourceCalls, hasLength(1));
  });

  test('a class that ended is left there; moving in it uses the version '
      'chosen since', () async {
    final h = harness();
    await playTo(h, 100);
    h.player.emitProcessingState(AudioProcessingState.completed);
    await pumpEventQueue();
    h.player.emitPlaying(false);
    await prefer(h, 'clean');
    expect(h.player.setSourceCalls, [original]);

    await h.notifier.playFrom(const Duration(seconds: 10));
    await pumpEventQueue();
    expect(h.player.setSourceCalls, [original, clean]);
    expect(h.player.seekCalls.last, const Duration(seconds: 10));
    expect(h.userState.completions, hasLength(1));
  });

  group("the user's download", () {
    test('plays as saved, whatever is chosen since', () async {
      final h = harness();
      await download(h);
      await h.load(a);
      await prefer(h, 'clean');
      expect(h.player.setSourceCalls, [Uri.file('/a')]);
      expect(h.state.audioVersion, isNull);
      await h.load(a);
      expect(h.player.setSourceCalls, everyElement(Uri.file('/a')));
      expect(h.state.audioVersion, isNull);
    });

    test('says which version it is', () async {
      final h = harness();
      await prefer(h, 'clean');
      await download(h);
      await prefer(h, null);
      await h.load(a);
      expect(h.state.audioVersion, 'clean');
    });
  });

  group('an automatic download', () {
    test('plays while it is the version chosen, and gives way when it is '
        'not', () async {
      final h = harness();
      await download(h, auto: true);
      await h.load(a);
      expect(h.player.setSourceCalls, [Uri.file('/a')]);
      await prefer(h, 'clean');
      expect(h.player.setSourceCalls, [Uri.file('/a'), clean]);
    });

    test('in the other version still plays when the class cannot be '
        'streamed', () async {
      final h = harness();
      await download(h, auto: true);
      await prefer(h, 'clean');
      h.player.failSource = (uri) => uri.scheme == 'https';
      await h.load(a);
      expect(h.player.setSourceCalls, [clean, Uri.file('/a')]);
      expect(h.state.error, isNull);
      expect(h.state.audioVersion, isNull);
    });
  });
}
