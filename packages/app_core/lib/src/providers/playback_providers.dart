import 'dart:async';

import 'package:app_services/app_services.dart';
import 'package:clock/clock.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../audio/audio_player_port.dart';
import '../audio/audio_session_port.dart';
import '../audio/just_audio_port.dart';
import '../audio/real_audio_session_port.dart';
import '../playback/class_parts.dart';
import '../playback/lecture_queue.dart';
import '../playback/next_lecture_finder.dart';
import '../playback/next_lecture_resolver.dart';
import '../playback/position_rules.dart';
import '../playback/resume_point.dart';
import '../playback/sleep_timer.dart';
import 'app_settings_provider.dart';
import 'audio_version_providers.dart';
import 'infrastructure_providers.dart';
import 'interface_language.dart';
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
  String get _playbackFailed => ref.read(interfaceWordsProvider).playbackFailed;
  DateTime? _lastSavedAt;

  late UserStateDataSource _userStateDS;

  /// The class loaded, kept outside [state] so saving works from onDispose
  /// without touching ref/state. Set in [load], cleared in [stop].
  _Current? _current;
  int _loadGeneration = 0;

  /// True from the start of a load until its start position is in place:
  /// position ticks meanwhile come from the previous source (still playing,
  /// or not yet replaced) and belong to no class, so they are ignored rather
  /// than shown or saved as the new class's.
  bool _positionPending = false;

  /// The class that just played to its end and is still loaded: its saved
  /// position is cleared (it starts over next time), so nothing may save
  /// its tail back (pausing at the end, switching away). Cleared once the
  /// listener moves within it again ([seek], or [play] replaying it).
  String? _finishedId;
  // Set when an interruption (a call, another app) paused playback, so its
  // end resumes only what it paused. Cleared by anything that supersedes it.
  bool _resumeAfterInterruption = false;
  bool _autoplayInFlight = false;

  Timer? _sleepTimer;

  /// The sleep timer paused playback, and nothing was asked to play since: a
  /// load still under way, or autoplay's next class, opens paused. Pausing
  /// the player alone would not hold them, as they play when they are ready.
  bool _slept = false;

  @override
  PlaybackState build() {
    _userStateDS = ref.read(userStateDataSourceProvider);
    _setupListeners();
    _setupSessionListeners();
    ref.listen(
      preferredAudioVersionProvider,
      (_, _) => unawaited(_applyAudioVersion()),
    );
    ref.onDispose(() {
      _sleepTimer?.cancel();
      _savePosition(force: true);
      _disposeSubscriptions();
    });
    return const PlaybackState();
  }

  void _setupListeners() {
    _subscriptions.add(
      _port.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
        if (playing) {
          // Also from the lock screen, which doesn't go through [play].
          _wake();
        } else {
          _savePosition(force: true);
        }
      }),
    );
    _subscriptions.add(
      _port.positionStream.listen((pos) {
        // The timer can be late where the device slept; the audio isn't.
        _checkSleep();
        if (_positionPending) return;
        // The player counts from the start of a part.
        if (state.part case PlayingPart(:final part)) {
          pos = part.start + pos;
          if (part.whole) {
            _current?.noteEnd(pos);
          } else if (pos > part.end) {
            pos = part.end;
          }
        }
        _current?.position = pos;
        state = state.copyWith(position: pos);
        _savePosition();
      }),
    );
    _subscriptions.add(
      _port.durationStream.listen((dur) {
        // Of a part, only its own.
        if (dur == null || (state.part?.part.whole ?? true) == false) return;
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
          _finishedId = finishedLecture?.id;
          _checkSleep();
          if (state.sleepTimer is SleepAtClassEnd) _sleep();
          if (finishedLecture == null) {
            _stopAtEnd();
          } else if (state.part case PlayingPart(:final list, :final part)) {
            if (part.whole) _recordCurrentFinished();
            unawaited(_afterParts(list));
          } else if (!_autoplayInFlight) {
            _autoplayInFlight = true;
            // Read the duration now: autoplay's load() of the next class
            // replaces the current record before the record call resumes.
            final seconds = _current?.duration.inSeconds ?? 0;
            unawaited(
              _recordLectureFinished(finishedLecture, durationSeconds: seconds),
            );
            // Stops only the class that ended: the listener may have
            // loaded another one while "next" was being looked up.
            void stopIfStillLoaded() {
              if (_current?.lecture.id == finishedLecture.id) _stopAtEnd();
            }

            _maybeAutoplayNext(finishedLecture)
                .then((didAutoplay) {
                  _autoplayInFlight = false;
                  if (!didAutoplay) stopIfStillLoaded();
                })
                .catchError((Object e, StackTrace _) {
                  _autoplayInFlight = false;
                  debugPrint('Autoplay next failed: $e');
                  stopIfStillLoaded();
                });
          }
        }
      }),
    );
    _subscriptions.add(
      _port.clipIndexStream.listen((index) {
        final playing = state.part;
        if (index == null || playing == null || _positionPending) return;
        if (index == playing.index || index >= playing.list.parts.length) {
          return;
        }
        if (_current?.reachedEnd ?? false) _recordCurrentFinished();
        _showPart(PlayingPart(playing.list, index));
        if (_port.isPlaying) _recordRecent(_current!);
        if (state.sleepTimer is SleepAtClassEnd) _sleep();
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
        _checkSleep(); // due during a call: its end resumes nothing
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
    // Hearing a part leaves the listener's own place in the class alone.
    if (current.isPart) return;
    if (current.lecture.id == _finishedId) return;
    // At the end of a whole class among others, the player may be in the next
    // one already before it says so.
    if (current.inParts && (current.reachedEnd || current.position < _justIn)) {
      return;
    }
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

  /// Loads [lecture] (its media for the preferred audio version, the one
  /// rule downloads follow too: [LecturePlayableMedia.mediaFor]) and plays it unless not [startPlaying]. Does
  /// nothing for a class with no playable media.
  ///
  /// [inQueue] when it is loaded to go through the app's [LectureQueue].
  /// Any other class that is chosen leaves the queue, so that what plays
  /// after it follows from where it was chosen.
  Future<void> load(
    Lecture lecture, {
    String? seriesId,
    Duration? startAt,
    bool startPlaying = true,
    bool inQueue = false,
  }) {
    final opensAgain =
        _current?.lecture.id == lecture.id &&
        _current?.inParts == false &&
        !atEnd &&
        seriesId == null;
    if (!inQueue && !opensAgain) ref.read(lectureQueueProvider)?.leave();
    if (!inQueue) _wake();
    return _load(
      lecture,
      seriesId: seriesId,
      startAt: startAt,
      startPlaying: startPlaying,
    );
  }

  /// Whether the class loaded played to its end and stands there: [play]
  /// does nothing then.
  bool get atEnd => _current != null && _current?.lecture.id == _finishedId;

  /// [load]; [from] is where the same class already is, when it is only
  /// opened again: shown and kept meanwhile, where a new class shows zero.
  Future<void> _load(
    Lecture lecture, {
    required String? seriesId,
    required Duration? startAt,
    required bool startPlaying,
    Duration from = Duration.zero,
  }) async {
    final media = lecture.mediaFor(ref.read(preferredAudioVersionProvider));
    if (media == null) return;
    // A later load supersedes this one: after each await, a superseded load
    // stops without touching the player or the state (no seek into the
    // newer class, no false error from the interrupted source).
    final generation = ++_loadGeneration;
    bool superseded() => generation != _loadGeneration;
    _resumeAfterInterruption = false;
    _slept = false;
    // The outgoing class keeps where it got to (the periodic save may be up
    // to an interval behind), unless it just finished.
    _savePosition(force: true);
    _finishedId = null;
    final duration = Duration(seconds: lecture.durationSeconds.round());
    final current = _current = _Current(
      lecture,
      duration,
      audioVersion: media.version,
      startAt: startAt,
      startPlaying: startPlaying,
    )..position = from;
    _positionPending = true;
    state = state.copyWith(
      currentLecture: lecture,
      duration: duration,
      // Not the previous class's position: nothing is known of this one's
      // until its start is in place.
      position: from,
      isLoading: true,
      error: null,
      seriesId: seriesId,
      audioVersion: media.version,
      part: null,
    );
    _lastSavedAt = null;

    try {
      // A paused load (startPlaying: false) leaves the audio session alone,
      // so it never interrupts other apps' audio; play() activates it.
      if (startPlaying)
        await ref.read(audioSessionPortProvider).setActive(true);
      if (superseded()) return;

      final opened = await _openSource(lecture, media, superseded);
      if (superseded()) return;
      current.audioVersion = opened;
      state = state.copyWith(audioVersion: opened);

      // An explicit start skips the saved position.
      final at =
          startAt ??
          resumePoint(await _userStateDS.getPlaybackPosition(lecture.id));
      if (superseded()) return;
      if (at != null) await _port.seek(at);
      if (superseded()) return;
      _positionPending = false;
      current
        ..position = at ?? Duration.zero
        ..started = true;
      state = state.copyWith(position: at ?? Duration.zero);
      // A failure the player reported on its error stream while a
      // downloaded file failed to open is over: the class streams instead.
      _checkSleep();
      if (!startPlaying || _slept) {
        state = state.copyWith(isLoading: false, error: null);
        if (current.playAsked) _recordRecent(current);
        return;
      }

      await _port.play();
      if (!superseded()) state = state.copyWith(error: null);

      _recordRecent(current);
    } catch (e, st) {
      if (superseded()) return;
      _positionPending = false;
      debugPrint('PlaybackNotifier.load failed: $e\n$st');
      state = state.copyWith(isLoading: false, error: _playbackFailed);
    }
  }

  /// Records the class as listened to, once each time it is loaded.
  void _recordRecent(_Current current) {
    if (current.recorded || current.isPart) return;
    current.recorded = true;
    final lecture = current.lecture;
    ref
        .read(recentsProvider.notifier)
        .record(UserTarget.lecture(lecture.id), lecture.title);
  }

  /// Opens the class loaded again when another version of its audio is
  /// preferred than the one it has open, where it is ([at], when given) and
  /// playing or paused as it was. Returns whether it did. A class that
  /// played to its end is left there until the listener moves in it ([seek]).
  Future<bool> _applyAudioVersion({Duration? at}) async {
    final current = _current;
    if (current == null ||
        current.inParts ||
        current.lecture.id == _finishedId) {
      return false;
    }
    final lecture = current.lecture;
    final media = lecture.mediaFor(ref.read(preferredAudioVersionProvider));
    if (media == null || media.version == current.audioVersion) return false;
    if (_playsDownload(ref.read(downloadServiceProvider).record(lecture.id))) {
      return false;
    }
    // One still opening, or that failed to, starts as it was asked to.
    final started = current.started;
    await _load(
      lecture,
      seriesId: state.seriesId,
      startAt: at ?? (started ? current.position : current.startAt),
      startPlaying: started ? state.isPlaying : current.startPlaying && !_slept,
      from: at ?? current.position,
    );
    return true;
  }

  /// Whether [record] plays whatever audio version is preferred: the user's
  /// download does, until they download it again. An automatic one, which
  /// they never see, gives way to the version they chose.
  static bool _playsDownload(DownloadedLecture? record) =>
      record != null && record.isFinished && !record.isAuto;

  /// Opens [lecture]'s audio and returns its version: the downloaded file
  /// when there is one to play ([_playsDownload]), else [media]'s URL. A
  /// downloaded file that won't open is forgotten and the class streamed
  /// instead. Stops early once [superseded].
  Future<String?> _openSource(
    Lecture lecture,
    MediaRepresentation media,
    bool Function() superseded,
  ) async {
    final downloads = ref.read(downloadServiceProvider);
    final record = downloads.record(lecture.id);
    final otherVersion =
        record != null &&
        !_playsDownload(record) &&
        record.audioVersion != media.version;
    final local = otherVersion ? null : await downloads.localUri(lecture.id);
    if (superseded()) return null;
    Future<void> setSource(Uri uri) => _port.setSource(
      uri,
      mediaId: media.url,
      title: lecture.title,
      album: lecture.subtitle,
    );

    try {
      await setSource(local ?? Uri.parse(media.url));
      return local == null ? media.version : record?.audioVersion;
    } on Object {
      if (superseded()) rethrow;
      if (local == null) {
        // Offline, say: an automatic download in the other version is
        // better than nothing.
        final other = otherVersion
            ? await downloads.localUri(lecture.id)
            : null;
        if (other == null || superseded()) rethrow;
        await setSource(other);
        return record!.audioVersion;
      }
      // The downloaded file can't be played (removed from a picked folder,
      // which can't be checked beforehand; permission revoked; damaged):
      // forget the download, so the class shows as not downloaded, and
      // stream it instead.
      await downloads.forgetUnplayable(lecture.id);
      if (superseded()) return null;
      await setSource(Uri.parse(media.url));
      return media.version;
    }
  }

  /// Plays [list] from its part at [from], one part after another: the
  /// player holds them all, so that it goes on, and the lock screen moves
  /// between them, while the app is in the background.
  ///
  /// Hearing a part changes nothing about its class: not the place saved in
  /// it, nor whether it was heard, nor what was played recently. A
  /// [ClassPart.whole] class is heard as any other, and the one at [from] goes
  /// on where the listener stopped in it.
  Future<void> playParts(
    ClassParts list, {
    int from = 0,
    bool startPlaying = true,
  }) async {
    if (list.parts.isEmpty) return;
    ref.read(lectureQueueProvider)?.leave();
    if (startPlaying) _wake();
    final generation = ++_loadGeneration;
    bool superseded() => generation != _loadGeneration;
    _resumeAfterInterruption = false;
    _slept = false;
    _savePosition(force: true);
    _positionPending = true;
    _showPart(PlayingPart(list, from));
    state = state.copyWith(isLoading: true, error: null, seriesId: null);
    try {
      if (startPlaying) {
        await ref.read(audioSessionPortProvider).setActive(true);
      }
      final clips = <AudioClip>[
        for (final (i, p) in list.parts.indexed)
          AudioClip(
            uri: await _uriOf(p.lecture),
            start: p.start,
            end: p.whole ? null : p.end,
            mediaId: '${list.id}#$i',
            title: p.title,
            album: list.title,
            artist: p.lecture.subtitle,
          ),
      ];
      final first = list.parts[from];
      final at = first.whole
          ? resumePoint(
              await _userStateDS.getPlaybackPosition(first.lecture.id),
            )
          : null;
      if (superseded()) return;
      await _port.setClips(
        clips,
        initialIndex: from,
        initialPosition: at ?? Duration.zero,
      );
      if (superseded()) return;
      _positionPending = false;
      if (at != null) {
        _current?.position = at;
        state = state.copyWith(position: at);
      }
      _current?.started = true;
      _checkSleep();
      if (startPlaying && !_slept) {
        await _port.play();
        if (!superseded()) _recordRecent(_current!);
      }
      if (!superseded()) state = state.copyWith(isLoading: false, error: null);
    } catch (e, st) {
      if (superseded()) return;
      _positionPending = false;
      debugPrint('PlaybackNotifier.playParts failed: $e\n$st');
      state = state.copyWith(isLoading: false, error: _playbackFailed);
    }
  }

  /// The listener's download of [lecture], else its URL.
  Future<Uri> _uriOf(Lecture lecture) async {
    final downloads = ref.read(downloadServiceProvider);
    if (_playsDownload(downloads.record(lecture.id))) {
      final local = await downloads.localUri(lecture.id);
      if (local != null) return local;
    }
    final media = lecture.mediaFor(ref.read(preferredAudioVersionProvider));
    if (media == null) throw StateError('${lecture.id} has no audio');
    return Uri.parse(media.url);
  }

  void _showPart(PlayingPart playing) {
    final ClassPart(:lecture, :start, :whole) = playing.part;
    final duration = Duration(seconds: lecture.durationSeconds.round());
    final media = lecture.mediaFor(ref.read(preferredAudioVersionProvider));
    _finishedId = null;
    _current = _Current(
      lecture,
      duration,
      audioVersion: media?.version,
      startAt: start,
      startPlaying: true,
      inParts: true,
      isPart: !whole,
    )..position = start;
    state = state.copyWith(
      currentLecture: lecture,
      duration: duration,
      position: start,
      audioVersion: media?.version,
      part: playing,
    );
  }

  /// The last part ended: what comes after the list, if anything does.
  Future<void> _afterParts(ClassParts list) async {
    final generation = _loadGeneration;
    ClassParts? next;
    if (ref.read(appSettingsProvider).autoplayNext) {
      try {
        next = await list.after?.call();
      } on Object catch (e) {
        debugPrint('What comes after ${list.id} failed: $e');
      }
    }
    if (generation != _loadGeneration) return;
    _checkSleep();
    if (next == null) return _stopAtEnd();
    await playParts(next, startPlaying: !_slept);
  }

  /// The next part, when there is one.
  Future<void> nextPart() async {
    final playing = state.part;
    if (playing == null || playing.isLast) return;
    _savePosition(force: true);
    await _port.seekToClip(playing.index + 1);
  }

  /// The start of this part, or the one before when it only began.
  Future<void> previousPart() async {
    final playing = state.part;
    if (playing == null) return;
    final began = state.position - playing.part.start < _justBegan;
    _savePosition(force: true);
    _finishedId = null;
    await _port.seekToClip(
      began && !playing.isFirst ? playing.index - 1 : playing.index,
    );
  }

  static const _justBegan = Duration(seconds: 5);
  static const _justIn = Duration(seconds: 2);
  static const _lastBit = Duration(seconds: 3);

  /// Goes on in the class past the end of the part that plays.
  Future<void> keepListening() async {
    final lecture = state.part?.part.lecture;
    if (lecture == null) return;
    await load(lecture, startAt: state.position);
  }

  /// The whole class that played in a list ended, or as good as.
  void _recordCurrentFinished() {
    if (_current case final current?) {
      unawaited(
        _recordLectureFinished(
          current.lecture,
          durationSeconds: current.duration.inSeconds,
        ),
      );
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

  /// Nothing plays after the class that just ended: playback stops where
  /// it ended, at the class's end. Never back at its start, which would set
  /// the finished class up to play again (and just_audio, still `playing`
  /// after completing, would really start it until the pause landed);
  /// pressing play does nothing ([play]).
  void _stopAtEnd() {
    cancelSleepTimer();
    // Where the player says it ended (its last tick), not the catalog's
    // length, which is rounded and can differ from the audio's.
    state = state.copyWith(
      isPlaying: false,
      position: _current?.position ?? state.position,
    );
    _port.pause();
  }

  Future<bool> _maybeAutoplayNext(Lecture finished) async {
    final on = ref.read(appSettingsProvider).autoplayNext;
    if (!on) return false;
    final next = await nextLecture(ref, finished, seriesId: state.seriesId);
    if (next == null) return false;
    final (lecture, seriesId) = next;
    if (lecture.playableMedia == null) return false;
    // From zero, even when the next class has a saved position. After the
    // sleep timer it only stands ready, for play to go on with: play does
    // nothing in a class that ended.
    _checkSleep();
    await load(
      lecture,
      seriesId: seriesId,
      startAt: Duration.zero,
      startPlaying: !_slept,
      inQueue: true,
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
      // The listener may have started something meanwhile.
      if (state.currentLecture != null) return;
      // In the queue, if that is where it was played from.
      await load(lecture, startPlaying: false, inQueue: true);
    } on Object {
      // Nothing to restore (missing class, storage error): start empty.
    }
  }

  /// Plays the class loaded. Does nothing for one that played to its end
  /// with nothing after it: playback stays stopped there until the listener
  /// moves within it ([seek], [playFrom]) or loads another class.
  Future<void> play() async {
    if (atEnd) return;
    _wake();
    final current = _current;
    await ref.read(audioSessionPortProvider).setActive(true);
    await _port.play();
    // One that was loaded paused is listened to from here, or from when it
    // has opened.
    if (current == null) return;
    current.playAsked = true;
    if (current.started) _recordRecent(current);
  }

  Future<void> pause() async {
    _resumeAfterInterruption = false;
    await _port.pause();
  }

  Future<void> stop() async {
    _loadGeneration++; // a load still in flight must not start playing
    _positionPending = false;
    _resumeAfterInterruption = false;
    _slept = false;
    _sleepTimer?.cancel();
    _savePosition(force: true);
    await _port.stop();
    await ref.read(audioSessionPortProvider).setActive(false);
    _lastSavedAt = null;
    _current = null;
    state = const PlaybackState();
  }

  /// Moves within the class loaded. Moving within a finished class makes
  /// its position worth keeping again.
  Future<void> seek(Duration position) async {
    if (_current?.lecture.id == _finishedId) {
      _finishedId = null;
      // It may have missed a change of audio version while it stood ended.
      if (await _applyAudioVersion(at: position)) return;
    }
    if (state.part case PlayingPart(:final part)) {
      // Elsewhere in the class is the class itself, not the part.
      if (part.contains(position)) return _port.seek(position - part.start);
      return load(
        part.lecture,
        startAt: position,
        startPlaying: state.isPlaying,
      );
    }
    await _port.seek(position);
  }

  /// Seeks to [position] and plays from there (a paused class starts; a
  /// playing one just moves).
  Future<void> playFrom(Duration position) async {
    await seek(position);
    if (!state.isPlaying) await play();
  }

  static const skipAmount = Duration(seconds: 10);

  Future<void> skipForward() => _skip(skipAmount);

  Future<void> skipBackward() => _skip(-skipAmount);

  Future<void> _skip(Duration by) async {
    final part = state.part?.part;
    if (part == null || part.whole) {
      return seek(skipTarget(state.position, by, state.duration));
    }
    // Within the part; past its end is the next one.
    final to = state.position + by;
    if (to >= part.end) return nextPart();
    await seek(to < part.start ? part.start : to);
  }

  Future<void> setSpeed(double speed) async {
    await _port.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }

  /// Pauses playback [after] this long, in place of any timer set. It goes on
  /// through pauses and from class to class. Does nothing with no class
  /// loaded.
  void sleepAfter(Duration after) =>
      _setSleepTimer(SleepAt(clock.now().add(after)));

  /// Gives a running [SleepAt] this much longer.
  void extendSleepTimer(Duration by) {
    if (state.sleepTimer case SleepAt(:final deadline)) {
      _setSleepTimer(SleepAt(deadline.add(by)));
    }
  }

  /// Pauses playback when the class loaded ends, whatever autoplay says; the
  /// next class then stands ready, paused at its start.
  void sleepAtClassEnd() => _setSleepTimer(const SleepAtClassEnd());

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    if (state.sleepTimer != null) state = state.copyWith(sleepTimer: null);
  }

  void _setSleepTimer(SleepTimer timer) {
    if (_current == null) return;
    _sleepTimer?.cancel();
    state = state.copyWith(sleepTimer: timer);
    if (timer is SleepAt) _sleepTimer = Timer(timer.left, _checkSleep);
  }

  /// Pauses if the timer is due.
  void _checkSleep() {
    if (state.sleepTimer case final SleepAt timer) {
      if (timer.isDue) {
        _sleep();
      } else if (_sleepTimer?.isActive != true) {
        // It ran early by the clock, which was set back meanwhile.
        _sleepTimer = Timer(timer.left, _checkSleep);
      }
    }
  }

  void _sleep() {
    cancelSleepTimer();
    _slept = true;
    _resumeAfterInterruption = false;
    _port.pause();
  }

  /// The listener asked to play: a timer that came due while playback was
  /// paused (the device may have held it back) must not pause it now.
  void _wake() {
    _slept = false;
    if (state.sleepTimer case SleepAt(isDue: true)) cancelSleepTimer();
  }
}

/// The class [PlaybackNotifier] has loaded, with its latest position and
/// duration from the player.
class _Current {
  _Current(
    this.lecture,
    this.duration, {
    required this.audioVersion,
    required this.startAt,
    required this.startPlaying,
    this.inParts = false,
    this.isPart = false,
  });

  final Lecture lecture;

  /// Only a part of it plays ([PlaybackNotifier.playParts]).
  final bool isPart;

  /// It plays in a list ([PlaybackNotifier.playParts]), a part or whole.
  final bool inParts;

  /// A whole class in a list was heard up to its last moments.
  bool reachedEnd = false;

  /// The player's place in the class is [at]. Back at the start straight after
  /// the end is the next one's place.
  void noteEnd(Duration at) {
    if (reachedEnd && at < PlaybackNotifier._justIn) return;
    reachedEnd =
        duration > Duration.zero && at >= duration - PlaybackNotifier._lastBit;
  }

  /// The version open (or being opened).
  String? audioVersion;

  /// How it was asked to start.
  final Duration? startAt;
  final bool startPlaying;

  /// Its audio is open and at its start position.
  bool started = false;

  /// The listener pressed play, maybe before it was [started].
  bool playAsked = false;

  /// It is among the recents ([PlaybackNotifier._recordRecent]).
  bool recorded = false;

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
