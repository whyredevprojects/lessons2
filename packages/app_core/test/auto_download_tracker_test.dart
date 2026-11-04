import 'package:app_core/app_core.dart';
import 'package:app_core/src/downloads/auto_download_tracker.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = Lecture(id: 'a', title: 'A', durationSeconds: 600);
const _b = Lecture(id: 'b', title: 'B', durationSeconds: 600);

PlaybackState _s(
  Lecture? lecture,
  int ms, {
  bool playing = true,
  bool loading = false,
  double speed = 1,
  String? error,
}) => PlaybackState(
  currentLecture: lecture,
  position: Duration(milliseconds: ms),
  isPlaying: playing,
  isLoading: loading,
  speed: speed,
  error: error,
);

/// Feeds [from]..[to] ms in [step] ms ticks; returns ids reported.
List<String> _play(
  ListeningTracker t,
  Lecture l,
  int from,
  int to, {
  int step = 200,
  double speed = 1,
  bool playing = true,
  bool loading = false,
}) {
  final fired = <String>[];
  for (var ms = from; ms <= to; ms += step) {
    final id = t.add(
      _s(l, ms, speed: speed, playing: playing, loading: loading),
    );
    if (id != null) fired.add(id);
  }
  return fired;
}

void main() {
  late ListeningTracker t;
  setUp(() => t = ListeningTracker(const Duration(seconds: 25)));

  test('fires once, after 25 s heard', () {
    t.add(_s(_a, 0)); // new class: sets nothing yet
    expect(_play(t, _a, 0, 24800), isEmpty);
    expect(_play(t, _a, 25000, 25200), ['a']);
    expect(_play(t, _a, 25400, 60000), isEmpty);
    expect(t.hasReached('a'), isTrue);
  });

  test('counts audio time: at 2× it takes half the updates', () {
    t.add(_s(_a, 0));
    // Each 200 ms tick at 2× moves the position 400 ms.
    final fired = _play(t, _a, 0, 25200, step: 400, speed: 2);
    expect(fired, ['a']);
  });

  test('a seek forward does not count', () {
    t.add(_s(_a, 0));
    _play(t, _a, 0, 10000);
    t.add(_s(_a, 300000)); // jumped 5 minutes ahead
    expect(t.hasReached('a'), isFalse);
    expect(_play(t, _a, 300200, 314800), isEmpty);
    expect(_play(t, _a, 315000, 315400), ['a']);
  });

  test('a seek back does not count', () {
    t.add(_s(_a, 0));
    _play(t, _a, 0, 20000);
    t.add(_s(_a, 0));
    expect(_play(t, _a, 0, 4800), isEmpty);
    expect(_play(t, _a, 5000, 5200), ['a']);
  });

  test('paused or loading updates do not count', () {
    t.add(_s(_a, 0));
    expect(_play(t, _a, 0, 60000, playing: false), isEmpty);
    expect(_play(t, _a, 0, 60000, loading: true), isEmpty);
    expect(t.hasReached('a'), isFalse);
  });

  test('pausing and resuming keeps the count', () {
    t.add(_s(_a, 0));
    _play(t, _a, 0, 15000);
    t.add(_s(_a, 15000, playing: false));
    t.add(_s(_a, 15000, playing: false));
    expect(_play(t, _a, 15200, 25000), ['a']);
  });

  test('changing class resets the count', () {
    t.add(_s(_a, 0));
    _play(t, _a, 0, 20000);
    // The first state of the new class still has the old position.
    t.add(_s(_b, 20000));
    expect(_play(t, _b, 0, 24800), isEmpty);
    expect(_play(t, _b, 25000, 25200), ['b']);
  });

  test('a class restored paused never fires', () {
    t.add(_s(null, 0, playing: false));
    t.add(_s(_a, 0, playing: false, loading: true));
    t.add(_s(_a, 120000, playing: false));
    expect(t.hasReached('a'), isFalse);
  });
}
