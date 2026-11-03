import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'audio_player_port.dart';

class JustAudioPort implements AudioPlayerPort {
  JustAudioPort()
    : _player = AudioPlayer(
        handleInterruptions: false,
        androidApplyAudioAttributes: false,
        handleAudioSessionActivation: false,
      ) {
    _playbackSubscription = _player.playbackEventStream.listen(
      (_) {},
      onError: (Object e, StackTrace _) => _errorController.add(e),
    );
  }

  final AudioPlayer _player;
  final _errorController = StreamController<Object>.broadcast();
  late final StreamSubscription<dynamic> _playbackSubscription;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<AudioProcessingState> get processingStateStream =>
      _player.processingStateStream.map(_mapState);

  @override
  Stream<Object> get errorStream => _errorController.stream;

  @override
  bool get isPlaying => _player.playing;

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  Future<void> setSource(
    Uri uri, {
    required String mediaId,
    required String title,
    String? album,
  }) => _player.setAudioSource(
    AudioSource.uri(
      uri,
      tag: MediaItem(id: mediaId, title: title, album: album),
    ),
  );

  /// Starts playback and completes at once. just_audio's own `play()`
  /// completes only when playback is paused, stopped or completes, so
  /// awaiting it would hold up everything after it (a caller showing
  /// something once a class starts saw it only after a pause). Its errors
  /// go to [errorStream].
  @override
  Future<void> play() {
    unawaited(_player.play().catchError((Object e) => _errorController.add(e)));
    return Future<void>.value();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> dispose() async {
    await _playbackSubscription.cancel();
    await _player.dispose();
    await _errorController.close();
  }

  AudioProcessingState _mapState(ProcessingState s) => switch (s) {
    ProcessingState.idle => AudioProcessingState.idle,
    ProcessingState.loading => AudioProcessingState.loading,
    ProcessingState.buffering => AudioProcessingState.buffering,
    ProcessingState.ready => AudioProcessingState.ready,
    ProcessingState.completed => AudioProcessingState.completed,
  };
}
