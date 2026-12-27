import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_core/app_core_testing.dart';

import 'support/playback_harness.dart';

/// Goes from a to z, until it is left.
class _Queue implements LectureQueue {
  var left = 0;

  @override
  bool holds(String lectureId) => left == 0 && lectureId == 'a';

  @override
  Future<Lecture?> after(String lectureId) async => lec('z');

  @override
  void leave() => left++;
}

void main() {
  late _Queue queue;
  late FakeAudioPlayerPort player;
  late ProviderContainer container;

  setUp(() {
    queue = _Queue();
    player = FakeAudioPlayerPort();
    container = ProviderContainer(
      overrides: [
        audioPlayerPortProvider.overrideWithValue(player),
        audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
        userStateDataSourceProvider.overrideWithValue(
          RecordingUserState(settings: const AppSettings(autoplayNext: true)),
        ),
        downloadServiceProvider.overrideWithValue(FakeDownloadService()),
        nextLectureResolverProvider.overrideWithValue(
          StubResolver({'a': (lec('b'), 's')}),
        ),
        lectureQueueProvider.overrideWithValue(queue),
      ],
    );
    addTearDown(container.dispose);
    container.listen(playbackProvider, (_, _) {});
  });

  PlaybackNotifier notifier() => container.read(playbackProvider.notifier);
  String? playing() => container.read(playbackProvider).currentLecture?.id;

  Future<void> end() async {
    player.emitProcessingState(AudioProcessingState.completed);
    await pumpEventQueue();
  }

  test(
    'a class played in the queue is followed by the queue\'s next',
    () async {
      await notifier().load(lec('a'), inQueue: true);
      await end();
      expect(playing(), 'z');
      expect(queue.left, 0);
    },
  );

  test('the same class chosen elsewhere is followed by what is after it '
      'there', () async {
    await notifier().load(lec('a'), seriesId: 's');
    expect(queue.left, 1);
    await end();
    expect(playing(), 'b');
  });

  test('moving within the queue\'s class stays in the queue', () async {
    await notifier().load(lec('a'), inQueue: true);
    await notifier().load(lec('a'), startAt: const Duration(seconds: 9));
    expect(queue.left, 0);
  });
}
