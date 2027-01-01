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

  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  });

  /// Opens parts of recordings to play one after another, at the start of
  /// the one at [initialIndex]. Positions and lengths are then the part's
  /// own, and the lock screen has next and previous.
  Future<void> setClips(
    List<AudioClip> clips, {
    int initialIndex = 0,
    Duration initialPosition = Duration.zero,
  });

  /// Which clip of [setClips] plays, also when it goes on by itself or from
  /// the lock screen.
  Stream<int?> get clipIndexStream;

  /// Moves to the start of another clip.
  Future<void> seekToClip(int index);

  /// Starts playback; completes once playback is asked to start, never
  /// waits for it to end (unlike just_audio's `play()`).
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);

  Future<void> dispose();
}

/// From [start] to [end] of the recording at [uri].
class AudioClip {
  const AudioClip({
    required this.uri,
    required this.start,
    this.end,
    required this.mediaId,
    required this.title,
    this.album,
    this.artist,
  });

  final Uri uri;
  final Duration start;

  /// Null for the end of the audio.
  final Duration? end;
  final String mediaId;
  final String title;
  final String? album;
  final String? artist;
}
