import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/playback_harness.dart';

Duration s(int n) => Duration(seconds: n);

ClassPart part(String id, int start, int end) =>
    ClassPart(lecture: lec(id), start: s(start), end: s(end), title: 'on $id');

void main() {
  late FakeAudioPlayerPort port;
  late RecordingUserState user;
  late ProviderContainer c;

  PlaybackNotifier player() => c.read(playbackProvider.notifier);
  PlaybackState state() => c.read(playbackProvider);
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    port = FakeAudioPlayerPort();
    user = RecordingUserState();
    c = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(port),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(user),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
      ],
    );
    addTearDown(c.dispose);
    c.listen(playbackProvider, (_, _) {});
  });

  final list = ClassParts(
    id: 'p1',
    title: 'Joy',
    parts: [part('a', 10, 40), part('b', 50, 90)],
  );

  test(
    'plays the parts of all classes, each at its place in its class',
    () async {
      await player().playParts(list);
      await settle();
      final clips = port.setClipsCalls.single;
      expect(clips.map((x) => (x.start, x.end, x.title, x.album)), [
        (s(10), s(40), 'on a', 'Joy'),
        (s(50), s(90), 'on b', 'Joy'),
      ]);
      expect(port.playCount, 1);
      port.emitPosition(s(5));
      await settle();
      expect(state().currentLecture!.id, 'a');
      expect(state().position, s(15));
      port.emitDuration(s(30)); // the part's own
      port.emitClipIndex(1);
      await settle();
      expect(state().part!.index, 1);
      expect(state().currentLecture!.id, 'b');
      expect(state().position, s(50));
      expect(state().duration, s(100));
    },
  );

  test(
    'leaves the classes as they were: no place, completion or recent',
    () async {
      await player().playParts(list);
      port.emitPosition(s(20));
      await settle();
      await player().pause();
      port.emitProcessingState(AudioProcessingState.completed);
      await settle();
      await player().stop();
      expect(
        user.calls.where(
          (x) =>
              x.startsWith('save') ||
              x.startsWith('mark') ||
              x.startsWith('clear') ||
              x.startsWith('record'),
        ),
        isEmpty,
      );
      expect(state().part, isNull);
    },
  );

  test('moves within a part, between parts, and out into the class', () async {
    await player().playParts(list);
    await player().seek(s(20));
    expect(port.seekCalls.last, s(10));
    await player().skipBackward();
    await settle();
    expect(state().position, s(10));
    await player().previousPart();
    await settle();
    expect(state().part!.index, 0);
    port.emitPosition(s(25));
    await settle();
    await player().skipForward();
    await settle();
    expect(state().part!.index, 1);
    port.emitPosition(s(8));
    await settle();
    await player().previousPart(); // its own start first
    await settle();
    expect(state().part!.index, 1);
    port.emitPosition(s(8));
    await settle();
    await player().keepListening();
    expect(state().part, isNull);
    expect(state().currentLecture!.id, 'b');
    expect(port.seekCalls.last, s(58));
    await player().playParts(list);
    await player().seek(s(80)); // after the end of the part
    expect(state().part, isNull);
    expect(port.seekCalls.last, s(80));
  });

  test('goes on to what comes after with autoplay, else stops', () async {
    final second = ClassParts(id: 'p2', title: 'Joy', parts: [part('c', 0, 9)]);
    final first = ClassParts(
      id: 'p1',
      title: 'Joy',
      parts: list.parts,
      after: () async => second,
    );
    await player().playParts(first, from: 1);
    port.emitProcessingState(AudioProcessingState.completed);
    await settle();
    await settle();
    expect(state().part!.list, second);
    port.emitProcessingState(AudioProcessingState.completed);
    await settle();
    await settle();
    expect(state().isPlaying, isFalse);
    expect(player().atEnd, isTrue);
  });

  test(
    'a sleep timer for the end of the class pauses after the part',
    () async {
      await player().playParts(list);
      player().sleepAtClassEnd();
      port.emitClipIndex(1);
      await settle();
      expect(state().isPlaying, isFalse);
      expect(state().part!.index, 1);
    },
  );

  test('a class chosen meanwhile wins over the parts', () async {
    final parts = player().playParts(list);
    await player().load(lec('z'), startAt: Duration.zero);
    await parts;
    expect(state().currentLecture!.id, 'z');
    expect(state().part, isNull);
  });

  group('a whole class in a list', () {
    final whole = ClassParts(
      id: 'mine',
      title: 'For the road',
      parts: [
        ClassPart.whole(lec('a')),
        ClassPart.whole(lec('b')),
        part('c', 10, 40),
      ],
    );
    final length = s(lec('a').durationSeconds.round());

    test('has no end but its own, and goes on where it was left', () async {
      await user.savePlaybackPosition('a', s(30), duration: length);
      await player().playParts(whole);
      await settle();
      expect(port.setClipsCalls.single.map((x) => x.end), [null, null, s(40)]);
      expect(port.clipsStartedAt, s(30));
      expect(state().position, s(30));
    });

    test('was heard once it ended, though not when it was skipped', () async {
      await player().playParts(whole);
      port.emitPosition(length - s(1));
      // The next one's place, before the player says it is there.
      port.emitPosition(Duration.zero);
      port.emitClipIndex(1);
      await settle();
      expect(user.completions.single, startsWith('markCompleted:a'));
      expect(await user.getPlaybackPosition('a'), isNull);
      port.emitPosition(s(20));
      await settle();
      await player().nextPart();
      await settle();
      expect(user.completions, hasLength(1));
      expect((await user.getPlaybackPosition('b'))!.position, s(20));
      expect(state().currentLecture!.id, 'c');
      port.emitPosition(s(29));
      port.emitProcessingState(AudioProcessingState.completed);
      await settle();
      expect(user.completions, hasLength(1));
    });
  });
}
