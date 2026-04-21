import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:data_models/data_models.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';
import 'offline_providers.dart';
import 'playback_state.dart';
import 'recents_providers.dart';

part 'playback_providers.g.dart';

@Riverpod(keepAlive: true)
AudioPlayer audioPlayer(Ref ref) {
  final player = AudioPlayer(
    handleInterruptions: false,
    androidApplyAudioAttributes: false,
    handleAudioSessionActivation: false,
  );
  ref.onDispose(() => player.dispose());
  return player;
}

@Riverpod(keepAlive: true)
class PlaybackNotifier extends _$PlaybackNotifier {
  AudioPlayer get _player => ref.read(audioPlayerProvider);
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  static const _positionSaveInterval = Duration(seconds: 5);
  static const _endOfLectureSlack = Duration(seconds: 2);
  DateTime? _lastSavedAt;

  @override
  PlaybackState build() {
    _setupListeners();
    _setupAudioSession();
    ref.onDispose(() {
      _saveCurrentPosition();
      _disposeSubscriptions();
    });
    return const PlaybackState();
  }

  void _setupListeners() {
    _subscriptions.add(
      _player.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
        if (!playing) {
          _saveCurrentPosition();
        }
      }),
    );
    _subscriptions.add(
      _player.positionStream.listen((pos) {
        state = state.copyWith(position: pos);
        _maybeSavePosition(pos);
      }),
    );
    _subscriptions.add(
      _player.durationStream.listen((dur) {
        state = state.copyWith(duration: dur);
      }),
    );
    _subscriptions.add(
      _player.processingStateStream.listen((procState) {
        if (procState == ProcessingState.loading ||
            procState == ProcessingState.buffering) {
          state = state.copyWith(isLoading: true);
        } else {
          state = state.copyWith(isLoading: false);
        }
        if (procState == ProcessingState.completed) {
          final finishedLecture = state.currentLecture;
          state = state.copyWith(isPlaying: false);
          _player.seek(Duration.zero);
          _player.pause();
          if (finishedLecture != null) {
            ref
                .read(userStateDataSourceProvider)
                .clearPlaybackPosition(finishedLecture.id);
          }
        }
      }),
    );
    _subscriptions.add(
      _player.playbackEventStream.listen(
        (_) {},
        onError: (Object _, StackTrace __) {
          state = state.copyWith(
            isLoading: false,
            error: 'Playback failed. Please try again.',
          );
        },
      ),
    );
  }

  void _maybeSavePosition(Duration pos) {
    final lecture = state.currentLecture;
    if (lecture == null) return;
    if (pos <= Duration.zero) return;
    final now = DateTime.now();
    final last = _lastSavedAt;
    if (last != null && now.difference(last) < _positionSaveInterval) return;
    _lastSavedAt = now;
    ref.read(userStateDataSourceProvider).savePlaybackPosition(
          lecture.id,
          pos,
          duration: state.duration,
        );
  }

  void _saveCurrentPosition() {
    final lecture = state.currentLecture;
    if (lecture == null) return;
    final pos = state.position;
    if (pos <= Duration.zero) return;
    _lastSavedAt = DateTime.now();
    ref.read(userStateDataSourceProvider).savePlaybackPosition(
          lecture.id,
          pos,
          duration: state.duration,
        );
  }

  Future<void> _setupAudioSession() async {
    final session = await AudioSession.instance;
    _subscriptions.add(
      session.interruptionEventStream.listen((event) {
        if (event.begin) {
          if (_player.playing) {
            _player.pause();
          }
        } else {
          if (event.type == AudioInterruptionType.pause ||
              event.type == AudioInterruptionType.duck) {
            _player.play();
          }
        }
      }),
    );
    _subscriptions.add(
      session.becomingNoisyEventStream.listen((_) {
        _player.pause();
      }),
    );
  }

  void _disposeSubscriptions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  Future<void> load(Lecture lecture, MediaRepresentation media) async {
    state = state.copyWith(
      currentLecture: lecture,
      currentMedia: media,
      isLoading: true,
      error: null,
    );
    _lastSavedAt = null;

    try {
      final localPath = ref.read(downloadServiceProvider).localPath(lecture.id);
      final uri = localPath != null ? Uri.file(localPath) : Uri.parse(media.url);

      final source = AudioSource.uri(
        uri,
        tag: MediaItem(
          id: media.url,
          title: lecture.title,
          album: lecture.subtitle,
        ),
      );
      await _player.setAudioSource(source);

      final saved = await ref
          .read(userStateDataSourceProvider)
          .getPlaybackPosition(lecture.id);
      final effectiveDuration = saved?.duration ?? _player.duration;
      final tooCloseToEnd = saved != null &&
          effectiveDuration != null &&
          (effectiveDuration - saved.position) < _endOfLectureSlack;
      final shouldResume = saved != null &&
          saved.position > Duration.zero &&
          !tooCloseToEnd;

      if (shouldResume) {
        await _player.seek(saved.position);
        // Leave paused — user must tap play to resume from the saved offset.
      } else {
        await _player.play();
      }

      // Record in recents
      ref
          .read(recentsProvider.notifier)
          .record(UserTarget.lecture(lecture.id), lecture.title);
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Playback failed. Please try again.',
      );
    }
  }

  Future<void> play() async => _player.play();
  Future<void> pause() async => _player.pause();

  Future<void> stop() async {
    _saveCurrentPosition();
    await _player.stop();
    _lastSavedAt = null;
    state = const PlaybackState();
  }

  Future<void> seek(Duration position) async => _player.seek(position);

  static const skipAamount = Duration(seconds: 10);

  Future<void> skipForward() async {
    final newPos = state.position + skipAamount;
    final dur = state.duration;
    await _player.seek(dur != null && newPos > dur ? dur : newPos);
  }

  Future<void> skipBackward() async {
    final newPos = state.position - skipAamount;
    await _player.seek(newPos < Duration.zero ? Duration.zero : newPos);
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }
}
