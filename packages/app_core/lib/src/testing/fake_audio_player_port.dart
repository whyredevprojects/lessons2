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

  bool _isPlaying = false;
  Duration _position_ = Duration.zero;
  Duration? _duration_;

  // Call recordings — tests assert on these.
  final List<Uri> setSourceCalls = [];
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
  @override
  Duration get position => _position_;
  @override
  Duration? get duration => _duration_;

  void emitPlaying(bool v) {
    _isPlaying = v;
    _playing.add(v);
  }

  void emitPosition(Duration p) {
    _position_ = p;
    _position.add(p);
  }

  void emitDuration(Duration? d) {
    _duration_ = d;
    _duration.add(d);
  }

  void emitProcessingState(AudioProcessingState s) => _processing.add(s);
  void emitError(Object e) => _errors.add(e);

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
  }
}
