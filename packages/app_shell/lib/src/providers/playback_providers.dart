import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../audio/audio_player_port.dart';
import '../audio/audio_session_port.dart';
import '../audio/just_audio_port.dart';
import '../audio/real_audio_session_port.dart';
import 'infrastructure_providers.dart';
import 'offline_providers.dart';
import 'playback_state.dart';
import 'recents_providers.dart';

part 'playback_providers.g.dart';

/// Whether finishing a lecture should automatically load the next sibling
/// (and walk one level up if needed). Session-only — resets to `false` each
/// app launch.
@Riverpod(keepAlive: true)
class AutoPlayNext extends _$AutoPlayNext {
  @override
  bool build() => false;

  void setValue(bool value) => state = value;
}

@Riverpod(keepAlive: true)
AudioPlayerPort audioPlayerPort(Ref ref) {
  final port = JustAudioPort();
  ref.onDispose(port.dispose);
  return port;
}

@Riverpod(keepAlive: true)
AudioSessionPort audioSessionPort(Ref ref) {
  final port = RealAudioSessionPort();
  // fire-and-forget; streams are valid immediately; errors are logged
  port.configure().catchError((Object e, StackTrace st) {
    // ignore: avoid_print
    print('AudioSession.configure() failed: $e\n$st');
  });
  ref.onDispose(port.dispose);
  return port;
}

@Riverpod(keepAlive: true)
class PlaybackNotifier extends _$PlaybackNotifier {
  AudioPlayerPort get _port => ref.read(audioPlayerPortProvider);
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  static const _positionSaveInterval = Duration(seconds: 5);
  static const _endOfLectureSlack = Duration(seconds: 2);
  DateTime? _lastSavedAt;

  // Cached so they can be used from onDispose without touching ref/state.
  // Invariant: _cachedLecture mirrors state.currentLecture; _cachedPosition
  // and _cachedDuration mirror state.position/duration. All three must be
  // updated together in load() and stop().
  late UserStateDataSource _userStateDS;
  Lecture? _cachedLecture;
  Duration _cachedPosition = Duration.zero;
  Duration? _cachedDuration;

  @override
  PlaybackState build() {
    _userStateDS = ref.read(userStateDataSourceProvider);
    _setupListeners();
    _setupSessionListeners();
    ref.onDispose(() {
      _saveCurrentPosition();
      _disposeSubscriptions();
    });
    return const PlaybackState();
  }

  void _setupListeners() {
    _subscriptions.add(
      _port.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
        if (!playing) {
          _saveCurrentPosition();
        }
      }),
    );
    _subscriptions.add(
      _port.positionStream.listen((pos) {
        _cachedPosition = pos;
        state = state.copyWith(position: pos);
        _maybeSavePosition(pos);
      }),
    );
    _subscriptions.add(
      _port.durationStream.listen((dur) {
        _cachedDuration = dur;
        state = state.copyWith(duration: dur);
      }),
    );
    _subscriptions.add(
      _port.processingStateStream.listen((procState) {
        if (procState == AudioProcessingState.loading ||
            procState == AudioProcessingState.buffering) {
          state = state.copyWith(isLoading: true);
        } else {
          state = state.copyWith(isLoading: false);
        }
        if (procState == AudioProcessingState.completed) {
          final finishedLecture = state.currentLecture;
          final finishedBreadcrumbs = state.breadcrumbTargets;
          state = state.copyWith(isPlaying: false);
          if (finishedLecture != null) {
            ref
                .read(userStateDataSourceProvider)
                .clearPlaybackPosition(finishedLecture.id);
          }
          if (finishedLecture != null && ref.read(autoPlayNextProvider)) {
            unawaited(_autoAdvance(finishedLecture, finishedBreadcrumbs));
          } else {
            _port.seek(Duration.zero);
            _port.pause();
          }
        }
      }),
    );
    _subscriptions.add(
      _port.errorStream.listen((e) {
        state = state.copyWith(
          isLoading: false,
          error: 'Playback failed. Please try again.',
        );
      }),
    );
  }

  void _setupSessionListeners() {
    final sessionPort = ref.read(audioSessionPortProvider);
    _subscriptions.add(
      sessionPort.interruptionStream.listen((interruption) {
        switch (interruption) {
          case AudioInterruption.begin:
            if (_port.isPlaying) _port.pause();
          case AudioInterruption.endShouldResume:
            _port.play();
          case AudioInterruption.endShouldNotResume:
            break;
        }
      }),
    );
    _subscriptions.add(
      sessionPort.becomingNoisyStream.listen((_) {
        _port.pause();
      }),
    );
  }

  void _maybeSavePosition(Duration pos) {
    final lecture = _cachedLecture;
    if (lecture == null) return;
    if (pos <= Duration.zero) return;
    final now = DateTime.now();
    final last = _lastSavedAt;
    if (last != null && now.difference(last) < _positionSaveInterval) return;
    _lastSavedAt = now;
    _userStateDS.savePlaybackPosition(
          lecture.id,
          pos,
          duration: _cachedDuration,
        );
  }

  void _saveCurrentPosition() {
    final lecture = _cachedLecture;
    if (lecture == null) return;
    final pos = _cachedPosition;
    if (pos <= Duration.zero) return;
    _lastSavedAt = DateTime.now();
    _userStateDS.savePlaybackPosition(
          lecture.id,
          pos,
          duration: _cachedDuration,
        );
  }

  void _disposeSubscriptions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
  }

  Future<void> load(
    Lecture lecture,
    MediaRepresentation media, {
    List<UserTarget> breadcrumbTargets = const [],
    bool autoPlay = false,
  }) async {
    _cachedLecture = lecture;
    _cachedPosition = Duration.zero;
    _cachedDuration = null;
    state = state.copyWith(
      currentLecture: lecture,
      currentMedia: media,
      isLoading: true,
      error: null,
      breadcrumbTargets: breadcrumbTargets,
    );
    _lastSavedAt = null;

    try {
      final localPath = ref.read(downloadServiceProvider).localPath(lecture.id);
      final uri =
          localPath != null ? Uri.file(localPath) : Uri.parse(media.url);

      await _port.setSource(
        uri,
        mediaId: media.url,
        title: lecture.title,
        album: lecture.subtitle,
      );

      final saved = await ref
          .read(userStateDataSourceProvider)
          .getPlaybackPosition(lecture.id);
      final effectiveDuration = saved?.duration ?? _port.duration;
      final tooCloseToEnd = saved != null &&
          effectiveDuration != null &&
          (effectiveDuration - saved.position) < _endOfLectureSlack;
      final shouldResume =
          saved != null && saved.position > Duration.zero && !tooCloseToEnd;

      if (shouldResume) {
        await _port.seek(saved.position);
        if (autoPlay) await _port.play();
        // else leave paused — user must tap play to resume from the saved offset.
      } else {
        await _port.play();
      }

      ref.read(recentsProvider.notifier).record(
            UserTarget.lecture(lecture.id),
            lecture.title,
            breadcrumbs: BreadcrumbRef.fromTargets(breadcrumbTargets),
          );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Playback failed. Please try again.',
      );
    }
  }

  Future<void> play() async => _port.play();
  Future<void> pause() async => _port.pause();

  Future<void> stop() async {
    _saveCurrentPosition();
    await _port.stop();
    _lastSavedAt = null;
    _cachedLecture = null;
    _cachedPosition = Duration.zero;
    _cachedDuration = null;
    state = const PlaybackState();
  }

  Future<void> _autoAdvance(
    Lecture finished,
    List<UserTarget> breadcrumbs,
  ) async {
    // Await pause so the player fully leaves `completed` state before
    // setAudioSource is called. Without this, an unawaited pause() can race
    // with play() inside load() and silence the next track.
    await _port.seek(Duration.zero);
    await _port.pause();

    final source = ref.read(contentDataSourceProvider);
    final result = await findNextLecture(source, finished, breadcrumbs);
    if (result == null || result.lecture.representations.isEmpty) return;
    // Abort if the user manually loaded a different lecture during the async gap.
    if (state.currentLecture?.id != finished.id) return;
    await load(
      result.lecture,
      result.lecture.representations.first,
      breadcrumbTargets: result.breadcrumbs,
      autoPlay: true,
    );
  }

  Future<void> seek(Duration position) async => _port.seek(position);

  static const skipAmount = Duration(seconds: 10);

  Future<void> skipForward() async {
    final newPos = state.position + skipAmount;
    final dur = state.duration;
    await _port.seek(dur != null && newPos > dur ? dur : newPos);
  }

  Future<void> skipBackward() async {
    final newPos = state.position - skipAmount;
    await _port.seek(newPos < Duration.zero ? Duration.zero : newPos);
  }

  Future<void> setSpeed(double speed) async {
    await _port.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }
}
