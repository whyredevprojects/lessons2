import 'dart:async';

import '../audio/audio_player_port.dart';

/// A controllable fake [AudioPlayerPort] for integration tests.
///
/// Streams are broadcast controllers so multiple listeners (PlaybackNotifier
/// + the test) can observe the same events. Call [emitPlaying],
/// [emitPosition], [emitDuration], [emitProcessingState], [emitError] from
/// tests to drive PlaybackNotifier through a deterministic playback timeline.
class FakeAudioPlayerPort implements AudioPlayerPort {
  final _playing = StreamController<bool>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _processing = StreamController<AudioProcessingState>.broadcast();
  final _errors = StreamController<Object>.broadcast();
  final _clipIndex = StreamController<int?>.broadcast();

  bool _isPlaying = false;

  // Call recordings — tests assert on these.
  final List<Uri> setSourceCalls = [];
  final List<List<AudioClip>> setClipsCalls = [];
  Duration? clipsStartedAt;
  int playCount = 0;
  int pauseCount = 0;
  int stopCount = 0;
  final List<Duration> seekCalls = [];
  final List<double> setSpeedCalls = [];

  @override
  Stream<bool> get playingStream => _playing.stream;
  @override
  Stream<Duration> get positionStream => _position.stream;
  @override
  Stream<Duration?> get durationStream => _duration.stream;
  @override
  Stream<AudioProcessingState> get processingStateStream => _processing.stream;
  @override
  Stream<Object> get errorStream => _errors.stream;

  @override
  bool get isPlaying => _isPlaying;

  void emitPlaying(bool v) {
    _isPlaying = v;
    _playing.add(v);
  }

  void emitPosition(Duration p) => _position.add(p);

  void emitDuration(Duration? d) => _duration.add(d);

  void emitProcessingState(AudioProcessingState s) => _processing.add(s);
  void emitError(Object e) => _errors.add(e);

  /// As when a clip goes on into the next, or the lock screen moves to one.
  void emitClipIndex(int index) => _clipIndex.add(index);

  @override
  Stream<int?> get clipIndexStream => _clipIndex.stream;

  @override
  Future<void> setClips(
    List<AudioClip> clips, {
    int initialIndex = 0,
    Duration initialPosition = Duration.zero,
  }) async {
    setClipsCalls.add(clips);
    clipsStartedAt = initialPosition;
    emitClipIndex(initialIndex);
    _processing.add(AudioProcessingState.ready);
  }

  @override
  Future<void> seekToClip(int index) async {
    emitClipIndex(index);
    emitPosition(Duration.zero);
  }

  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) async {
    setSourceCalls.add(uri);
    _processing.add(AudioProcessingState.ready);
  }

  @override
  Future<void> play() async {
    playCount++;
    emitPlaying(true);
  }

  @override
  Future<void> pause() async {
    pauseCount++;
    emitPlaying(false);
  }

  @override
  Future<void> stop() async {
    stopCount++;
    emitPlaying(false);
  }

  @override
  Future<void> seek(Duration position) async {
    seekCalls.add(position);
    emitPosition(position);
  }

  @override
  Future<void> setSpeed(double speed) async => setSpeedCalls.add(speed);

  @override
  Future<void> dispose() async {
    await _playing.close();
    await _position.close();
    await _duration.close();
    await _processing.close();
    await _errors.close();
    await _clipIndex.close();
  }
}
