import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../audio/audio_player_port.dart';
import '../audio/audio_session_port.dart';
import '../audio/just_audio_port.dart';
import '../audio/real_audio_session_port.dart';
import '../playback/next_lecture_finder.dart';
import 'infrastructure_providers.dart';
import 'offline_providers.dart';
import 'playback_state.dart';
import 'recents_providers.dart';

part 'playback_providers.g.dart';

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
  // and _cachedDuration mirror state.position/duration. All four must be
  // updated together in load() and stop().
  late UserStateDataSource _userStateDS;
  Lecture? _cachedLecture;
  Duration _cachedPosition = Duration.zero;
  Duration? _cachedDuration;
  List<UserTarget> _currentBreadcrumbTargets = const [];
  List<UserTarget> get currentBreadcrumbTargets => _currentBreadcrumbTargets;
  bool _autoplayInFlight = false;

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
          if (finishedLecture == null) {
            _parkAtEnd();
          } else if (!_autoplayInFlight) {
            _autoplayInFlight = true;
            ref
                .read(userStateDataSourceProvider)
                .clearPlaybackPosition(finishedLecture.id);
            _maybeAutoplayNext(finishedLecture)
                .then((didAutoplay) {
                  _autoplayInFlight = false;
                  if (!didAutoplay) _parkAtEnd();
                })
                .catchError((Object _, StackTrace __) {
                  _autoplayInFlight = false;
                  _parkAtEnd();
                });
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
    bool forcePlay = false,
  }) async {
    _cachedLecture = lecture;
    _cachedPosition = Duration.zero;
    _cachedDuration = null;
    _currentBreadcrumbTargets = breadcrumbTargets;
    state = state.copyWith(
      currentLecture: lecture,
      currentMedia: media,
      isLoading: true,
      error: null,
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

      if (forcePlay) {
        await _port.play();
      } else {
        final saved = await ref
            .read(userStateDataSourceProvider)
            .getPlaybackPosition(lecture.id);
        final effectiveDuration = saved?.duration ?? _port.duration;
        final tooCloseToEnd =
            saved != null &&
            effectiveDuration != null &&
            (effectiveDuration - saved.position) < _endOfLectureSlack;
        final shouldResume =
            saved != null && saved.position > Duration.zero && !tooCloseToEnd;

        if (shouldResume) {
          await _port.seek(saved.position);
          // Leave paused — user must tap play to resume from the saved offset.
        } else {
          await _port.play();
        }
      }

      ref
          .read(recentsProvider.notifier)
          .record(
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

  void _parkAtEnd() {
    state = state.copyWith(isPlaying: false);
    _port.seek(Duration.zero);
    _port.pause();
  }

  Future<bool> _maybeAutoplayNext(Lecture finished) async {
    final on = await ref.read(userStateDataSourceProvider).getAutoplayNext();
    if (!on) return false;
    final finder = NextLectureFinder(ref.read(contentDataSourceProvider));
    final next = await finder.findNext(finished, _currentBreadcrumbTargets);
    if (next == null || next.representations.isEmpty) return false;
    await load(
      next,
      next.representations.first,
      breadcrumbTargets: _currentBreadcrumbTargets,
      forcePlay: true,
    );
    return true;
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
    _currentBreadcrumbTargets = const [];
    state = const PlaybackState();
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

@Riverpod(keepAlive: true)
class AutoplayNextNotifier extends _$AutoplayNextNotifier {
  @override
  Stream<bool> build() =>
      ref.watch(userStateDataSourceProvider).watchAutoplayNext();

  Future<void> toggle() async {
    final ds = ref.read(userStateDataSourceProvider);
    final current = await ds.getAutoplayNext();
    await ds.setAutoplayNext(!current);
  }
}
