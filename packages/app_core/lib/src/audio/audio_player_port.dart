import 'dart:async';

enum AudioProcessingState { idle, loading, buffering, ready, completed }

/// Contract between [PlaybackNotifier] and the audio engine.
/// Production binds [JustAudioPort]; tests bind a fake.
abstract interface class AudioPlayerPort {
  Stream<bool> get playingStream;
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<AudioProcessingState> get processingStateStream;

  /// Runtime playback errors (e.g. network drop, codec failure).
  Stream<Object> get errorStream;

  bool get isPlaying;
  Duration get position;
  Duration? get duration;

  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  });

  /// Starts playback; completes once playback is asked to start, never
  /// waits for it to end (unlike just_audio's `play()`).
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);

  Future<void> dispose();
}
