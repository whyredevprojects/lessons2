import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../audio/audio_player_port.dart';
import '../audio/audio_session_port.dart';
import '../audio/just_audio_port.dart';
import '../audio/real_audio_session_port.dart';
import '../playback/next_lecture_finder.dart';
import '../playback/next_lecture_resolver.dart';
import '../playback/resume_point.dart';
import 'app_settings_provider.dart';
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
    debugPrint('AudioSession.configure() failed: $e\n$st');
  });
  ref.onDispose(port.dispose);
  return port;
}

/// Autoplay's notion of "next": by default the catalog tree walk
/// ([NextLectureFinder]). A shell overrides it to change that rule.
@Riverpod(keepAlive: true)
NextLectureResolver nextLectureResolver(Ref ref) =>
    NextLectureFinder(ref.watch(contentDataSourceProvider));

@Riverpod(keepAlive: true)
class PlaybackNotifier extends _$PlaybackNotifier {
  AudioPlayerPort get _port => ref.read(audioPlayerPortProvider);
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  static const _positionSaveInterval = Duration(seconds: 5);
  static const _playbackFailed = 'Playback failed. Please try again.';
  DateTime? _lastSavedAt;

  late UserStateDataSource _userStateDS;

  /// The class loaded, kept outside [state] so saving works from onDispose
  /// without touching ref/state. Set in [load], cleared in [stop].
  _Current? _current;
  int _loadGeneration = 0;
  // Set when an interruption (a call, another app) paused playback, so its
  // end resumes only what it paused. Cleared by anything that supersedes it.
  bool _resumeAfterInterruption = false;
  bool _autoplayInFlight = false;

  @override
  PlaybackState build() {
    _userStateDS = ref.read(userStateDataSourceProvider);
    _setupListeners();
    _setupSessionListeners();
    ref.onDispose(() {
      _savePosition(force: true);
      _disposeSubscriptions();
    });
    return const PlaybackState();
  }

  void _setupListeners() {
    _subscriptions.add(
      _port.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
        if (!playing) {
          _savePosition(force: true);
        }
      }),
    );
    _subscriptions.add(
      _port.positionStream.listen((pos) {
        _current?.position = pos;
        state = state.copyWith(position: pos);
        _savePosition();
      }),
    );
    _subscriptions.add(
      _port.durationStream.listen((dur) {
        if (dur == null) return;
        _current?.duration = dur;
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
            // Read the duration now: autoplay's load() of the next class
            // replaces the current record before the record call resumes.
            final seconds = _current?.duration.inSeconds ?? 0;
            unawaited(
              _recordLectureFinished(finishedLecture, durationSeconds: seconds),
            );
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
        state = state.copyWith(isLoading: false, error: _playbackFailed);
      }),
    );
  }

  void _setupSessionListeners() {
    final sessionPort = ref.read(audioSessionPortProvider);
    _subscriptions.add(
      sessionPort.interruptionStream.listen((interruption) {
        switch (interruption) {
          case AudioInterruption.begin:
            if (_port.isPlaying) {
              _resumeAfterInterruption = true;
              _port.pause();
            }
          case AudioInterruption.endShouldResume:
            // Resume only playback the interruption itself paused: a class
            // the listener had paused stays paused after a call ends.
            if (_resumeAfterInterruption) {
              _resumeAfterInterruption = false;
              play();
            }
          case AudioInterruption.endShouldNotResume:
            _resumeAfterInterruption = false;
        }
      }),
    );
    _subscriptions.add(
      sessionPort.becomingNoisyStream.listen((_) {
        _resumeAfterInterruption = false;
        _port.pause();
      }),
    );
  }

  /// Saves the current class's position: at most every
  /// [_positionSaveInterval] while playing, or now when [force]d (pause,
  /// stop, dispose).
  void _savePosition({bool force = false}) {
    final current = _current;
    if (current == null || current.position <= Duration.zero) return;
    final now = DateTime.now();
    final last = _lastSavedAt;
    if (!force &&
        last != null &&
        now.difference(last) < _positionSaveInterval) {
      return;
    }
    _lastSavedAt = now;
    _userStateDS.savePlaybackPosition(
      current.lecture.id,
      current.position,
      duration: current.duration,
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
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
  }) async {
    // A later load supersedes this one: after each await, a superseded load
    // stops without touching the player or the state (no seek into the
    // newer class, no false error from the interrupted source).
    final generation = ++_loadGeneration;
    bool superseded() => generation != _loadGeneration;
    _resumeAfterInterruption = false;
    final duration = Duration(seconds: lecture.durationSeconds.round());
    _current = _Current(lecture, duration);
    state = state.copyWith(
      currentLecture: lecture,
      duration: duration,
      isLoading: true,
      error: null,
      seriesId: seriesId,
    );
    _lastSavedAt = null;

    try {
      // A paused load (startPlaying: false) leaves the audio session alone,
      // so it never interrupts other apps' audio; play() activates it.
      if (startPlaying)
        await ref.read(audioSessionPortProvider).setActive(true);
      if (superseded()) return;

      await _openSource(lecture, media, superseded);
      if (superseded()) return;

      // An explicit start skips the saved position.
      final at =
          startAt ??
          resumePoint(await _userStateDS.getPlaybackPosition(lecture.id));
      if (superseded()) return;
      if (at != null) await _port.seek(at);
      if (superseded()) return;
      if (!startPlaying) {
        state = state.copyWith(isLoading: false);
        return;
      }

      await _port.play();

      ref
          .read(recentsProvider.notifier)
          .record(UserTarget.lecture(lecture.id), lecture.title);
    } catch (e, st) {
      if (superseded()) return;
      debugPrint('PlaybackNotifier.load failed: $e\n$st');
      state = state.copyWith(isLoading: false, error: _playbackFailed);
    }
  }

  /// Opens [lecture]'s audio: the downloaded file when there is one, else
  /// [media]'s URL. A downloaded file that won't open is forgotten and the
  /// class streamed instead. Stops early once [superseded].
  Future<void> _openSource(
    Lecture lecture,
    MediaRepresentation media,
    bool Function() superseded,
  ) async {
    final downloads = ref.read(downloadServiceProvider);
    final local = await downloads.localUri(lecture.id);
    if (superseded()) return;
    Future<void> setSource(Uri uri) => _port.setSource(
      uri,
      mediaId: media.url,
      title: lecture.title,
      album: lecture.subtitle,
    );

    try {
      await setSource(local ?? Uri.parse(media.url));
    } on Object {
      if (local == null || superseded()) rethrow;
      // The downloaded file can't be played (removed from a picked folder,
      // which can't be checked beforehand; permission revoked; damaged):
      // forget the download, so the class shows as not downloaded, and
      // stream it instead.
      await downloads.forgetUnplayable(lecture.id);
      if (superseded()) return;
      await setSource(Uri.parse(media.url));
    }
  }

  Future<void> _recordLectureFinished(
    Lecture finished, {
    required int durationSeconds,
  }) async {
    await _userStateDS.clearPlaybackPosition(finished.id);
    await _userStateDS.markCompleted(
      finished.id,
      durationSeconds: durationSeconds,
    );
  }

  void _parkAtEnd() {
    state = state.copyWith(isPlaying: false);
    _port.seek(Duration.zero);
    _port.pause();
  }

  Future<bool> _maybeAutoplayNext(Lecture finished) async {
    final on = ref.read(appSettingsProvider).autoplayNext;
    if (!on) return false;
    final next = await ref
        .read(nextLectureResolverProvider)
        .findNext(finished, seriesId: state.seriesId);
    if (next == null) return false;
    final (nextLecture, nextSeriesId) = next;
    final media = nextLecture.playableMedia;
    if (media == null) return false;
    // From zero, even when the next class has a saved position.
    await load(
      nextLecture,
      media,
      seriesId: nextSeriesId,
      startAt: Duration.zero,
    );
    return true;
  }

  bool _restoreTried = false;

  /// On app start: loads the class played most recently, paused at its saved
  /// position, so pressing play continues where the listener stopped. Does
  /// nothing when something is already loaded, when that class was finished
  /// (no saved position) or is no longer in the catalog, or on later calls.
  Future<void> restoreLast() async {
    if (_restoreTried || state.currentLecture != null) return;
    _restoreTried = true;
    try {
      final ds = _userStateDS;
      final recents = [
        for (final r in await ds.getRecentItems())
          if (r.target case LectureUserTarget(:final id))
            (id: id, at: r.playedAt),
      ]..sort((a, b) => b.at.compareTo(a.at));
      final last = recents.firstOrNull;
      if (last == null) return;
      if (await ds.getPlaybackPosition(last.id) == null) return;
      final lecture = await ref
          .read(contentDataSourceProvider)
          .getLecture(last.id);
      final media = lecture.playableMedia;
      if (media == null) return;
      // The listener may have started something meanwhile.
      if (state.currentLecture != null) return;
      await load(lecture, media, startPlaying: false);
    } on Object {
      // Nothing to restore (missing class, storage error): start empty.
    }
  }

  Future<void> play() async {
    await ref.read(audioSessionPortProvider).setActive(true);
    await _port.play();
  }

  Future<void> pause() async {
    _resumeAfterInterruption = false;
    await _port.pause();
  }

  Future<void> stop() async {
    _loadGeneration++; // a load still in flight must not start playing
    _resumeAfterInterruption = false;
    _savePosition(force: true);
    await _port.stop();
    await ref.read(audioSessionPortProvider).setActive(false);
    _lastSavedAt = null;
    _current = null;
    state = const PlaybackState();
  }

  Future<void> seek(Duration position) async => _port.seek(position);

  /// Seeks to [position] and plays from there (a paused class starts; a
  /// playing one just moves).
  Future<void> playFrom(Duration position) async {
    await seek(position);
    if (!state.isPlaying) await play();
  }

  static const skipAmount = Duration(seconds: 10);

  /// Where a skip of [delta] from [from] lands: clamped to zero and to
  /// [total], where a non-positive [total] (length unknown) sets no end.
  static Duration skipTarget(Duration from, Duration delta, Duration total) {
    final target = from + delta;
    if (target < Duration.zero) return Duration.zero;
    if (total > Duration.zero && target > total) return total;
    return target;
  }

  Future<void> skipForward() async =>
      _port.seek(skipTarget(state.position, skipAmount, state.duration));

  Future<void> skipBackward() async =>
      _port.seek(skipTarget(state.position, -skipAmount, state.duration));

  /// The length to show for a class that is not loaded: the saved length
  /// when there is one, else the catalog's.
  static Duration savedDisplayDuration(
    PlaybackPositionItem? saved,
    Lecture lecture,
  ) {
    final savedDuration = saved?.duration ?? Duration.zero;
    return savedDuration > Duration.zero
        ? savedDuration
        : Duration(seconds: lecture.durationSeconds.round());
  }

  /// Seeks a class that is not loaded: moves its saved position to
  /// [position] (of [duration]) without touching the player.
  Future<void> seekSaved(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) => _userStateDS.savePlaybackPosition(
    lectureId,
    position,
    duration: duration,
  );

  /// Skips a class that is not loaded by [delta] from its saved position
  /// [from], clamped as [skipTarget] does to [total].
  Future<void> skipSaved(
    String lectureId, {
    required Duration from,
    required Duration delta,
    required Duration total,
  }) => seekSaved(lectureId, skipTarget(from, delta, total), duration: total);

  Future<void> setSpeed(double speed) async {
    await _port.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }
}

/// The class [PlaybackNotifier] has loaded, with its latest position and
/// duration from the player.
class _Current {
  _Current(this.lecture, this.duration);

  final Lecture lecture;
  Duration position = Duration.zero;
  Duration duration;
}

@Riverpod(keepAlive: true)
class AutoplayNextNotifier extends _$AutoplayNextNotifier {
  @override
  bool build() => ref.watch(appSettingsProvider).autoplayNext;

  Future<void> toggle() async {
    await ref.read(appSettingsProvider.notifier).setAutoplayNext(!state);
  }
}
