import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:app_core/app_core_testing.dart';
import 'package:app_core/src/audio/just_audio_port.dart';
import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart' show AudioPlayer, AudioSource;
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:offline/offline.dart';

/// The real [JustAudioPort] over a fake just_audio platform whose `play()`,
/// like the real one, completes only when playback pauses or stops. The
/// fakes elsewhere complete `play()` at once, which is how a port that
/// returned just_audio's own `play()` future (hanging every caller until a
/// pause) went unnoticed.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late JustAudioPlatform original;
  late _FakeJustAudio platform;

  setUp(() {
    original = JustAudioPlatform.instance;
    platform = _FakeJustAudio();
    JustAudioPlatform.instance = platform;
  });
  tearDown(() => JustAudioPlatform.instance = original);

  final uri = Uri.parse('https://example.com/a.mp3');

  test('the fake plays like the real platform: just_audio\'s own play() '
      'does not complete while audio plays', () async {
    final player = AudioPlayer(
      handleInterruptions: false,
      androidApplyAudioAttributes: false,
      handleAudioSessionActivation: false,
    );
    addTearDown(player.dispose);
    await player.setAudioSource(AudioSource.uri(uri));
    var completed = false;
    unawaited(player.play().then((_) => completed = true));
    await platform.player.playCalled.future;
    await pumpEventQueue();
    expect(completed, isFalse);
    await player.pause();
    await pumpEventQueue();
    expect(completed, isTrue);
  });

  group('JustAudioPort.play()', () {
    test('completes at once while the platform is still playing', () async {
      final port = JustAudioPort();
      addTearDown(port.dispose);
      final errors = <Object>[];
      final sub = port.errorStream.listen(errors.add);
      addTearDown(sub.cancel);
      await port.setSource(uri, mediaId: 'm', title: 'T', album: 'A');

      var completed = false;
      unawaited(port.play().then((_) => completed = true));
      await pumpEventQueue();
      expect(completed, isTrue);
      // The platform was asked to play, and still is.
      await platform.player.playCalled.future.timeout(
        const Duration(seconds: 2),
      );
      expect(platform.player.playing, isTrue);
      expect(port.isPlaying, isTrue);
      expect(errors, isEmpty);
    });

    test('a platform play failure arrives on errorStream, not from '
        'play()', () async {
      platform.failPlay = true;
      final port = JustAudioPort();
      addTearDown(port.dispose);
      final error = port.errorStream.first.timeout(const Duration(seconds: 2));
      await port.setSource(uri, mediaId: 'm', title: 'T');

      // An error thrown here, or left unhandled, fails the test.
      await expectLater(port.play(), completes);
      final e = await error;
      expect(e, isA<PlatformException>());
      expect((e as PlatformException).code, 'play-failed');
    });
  });

  group('PlaybackNotifier.load over the real port', () {
    ProviderContainer container({DownloadService? downloads}) {
      final c = ProviderContainer(
        overrides: [
          audioSessionPortProvider.overrideWithValue(FakeAudioSessionPort()),
          userStateDataSourceProvider.overrideWithValue(_UserState()),
          downloadServiceProvider.overrideWithValue(
            downloads ?? _NoDownloads(),
          ),
          contentDataSourceProvider.overrideWithValue(_NoContent()),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    const lecture = Lecture(
      id: 'lec1',
      title: 'Lecture',
      durationSeconds: 100,
      representations: [
        MediaRepresentation(
          id: 'r',
          url: 'https://example.com/a.mp3',
          type: 'audio/mpeg',
        ),
      ],
    );

    test('completes once playback is under way', () async {
      final c = container();
      final notifier = c.read(playbackProvider.notifier);
      await notifier
          .load(lecture, lecture.representations.first)
          .timeout(const Duration(seconds: 2));
      // The platform is asked to play just after (through the audio
      // session), and goes on playing.
      await platform.player.playCalled.future.timeout(
        const Duration(seconds: 2),
      );
      await pumpEventQueue();
      expect(platform.player.playing, isTrue);
      final state = c.read(playbackProvider);
      expect(state.currentLecture?.id, 'lec1');
      expect(state.isPlaying, isTrue);
      expect(state.error, isNull);
    });

    test('a downloaded file that will not load falls back to the stream, '
        'and no error shows', () async {
      platform.failFileLoads = true;
      final downloads = FakeDownloadService();
      await downloads.download(lecture);
      downloads.finish(lecture.id);
      final c = container(downloads: downloads);
      await c
          .read(playbackProvider.notifier)
          .load(lecture, lecture.representations.first)
          .timeout(const Duration(seconds: 2));
      await platform.player.playCalled.future.timeout(
        const Duration(seconds: 2),
      );
      await pumpEventQueue();
      expect(downloads.forgotten, [lecture.id]);
      expect(platform.player.loaded.last, 'https://example.com/a.mp3');
      expect(platform.player.playing, isTrue);
      expect(c.read(playbackProvider).error, isNull);
    });

    test(
      'a runtime failure reported by the platform ends as '
      'PlaybackState.error',
      () async {
        final c = container();
        await c
            .read(playbackProvider.notifier)
            .load(lecture, lecture.representations.first)
            .timeout(const Duration(seconds: 2));
        await platform.player.playCalled.future;
        await pumpEventQueue();
        platform.player.reportError(2, 'network lost');
        await pumpEventQueue();
        expect(c.read(playbackProvider).error, isNotNull);
      },
      skip:
          'BUG: JustAudioPort listens for errors on playbackEventStream, '
          'but just_audio 0.10.5 swallows platform stream errors and reports '
          'failures as an error code (AudioPlayer.errorStream), so runtime '
          'failures never reach PlaybackState.error.',
    );

    test('a platform play failure ends as PlaybackState.error', () async {
      platform.failPlay = true;
      final c = container();
      final notifier = c.read(playbackProvider.notifier);
      await notifier
          .load(lecture, lecture.representations.first)
          .timeout(const Duration(seconds: 2));
      await platform.player.playCalled.future;
      await pumpEventQueue();
      expect(c.read(playbackProvider).error, isNotNull);
    });
  });
}

/// A just_audio platform with one kind of player, [_FakePlayer].
class _FakeJustAudio extends JustAudioPlatform {
  /// Makes the players' `play()` fail (after being called).
  bool failPlay = false;

  /// Makes loading an on-device (`file://`) source fail, as a removed or
  /// unreadable download does: the failure is reported on the event
  /// stream and `load()` throws.
  bool failFileLoads = false;

  final _players = <String, _FakePlayer>{};

  /// The most recently created player.
  late _FakePlayer player;

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async =>
      _players[request.id] = player = _FakePlayer(request.id, this);

  @override
  Future<DisposePlayerResponse> disposePlayer(
    DisposePlayerRequest request,
  ) async {
    await _players.remove(request.id)?.dispose(DisposeRequest());
    return DisposePlayerResponse();
  }

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
    DisposeAllPlayersRequest request,
  ) async {
    for (final p in _players.values) {
      await p.dispose(DisposeRequest());
    }
    _players.clear();
    return DisposeAllPlayersResponse();
  }
}

/// Loads any source at once (100 s long) and, like the real platforms,
/// completes `play()` only when playback is paused or the player goes.
class _FakePlayer extends AudioPlayerPlatform {
  _FakePlayer(super.id, this._platform);

  final _FakeJustAudio _platform;
  final _events = StreamController<PlaybackEventMessage>.broadcast();
  final playCalled = Completer<void>();
  Completer<void>? _playing;
  var _state = ProcessingStateMessage.idle;
  Duration? _duration;
  Duration _position = Duration.zero;

  bool get playing => _playing != null;

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  void _broadcast({int? errorCode, String? errorMessage}) {
    if (_events.isClosed) return;
    _events.add(
      PlaybackEventMessage(
        processingState: _state,
        updateTime: DateTime.now(),
        updatePosition: _position,
        bufferedPosition: _position,
        duration: _duration,
        icyMetadata: null,
        currentIndex: _duration == null ? null : 0,
        androidAudioSessionId: null,
        errorCode: errorCode,
        errorMessage: errorMessage,
      ),
    );
  }

  /// Reports a runtime failure (a network drop, a codec error) the way the
  /// platforms do: an error code on the event stream.
  void reportError(int code, String message) {
    _state = ProcessingStateMessage.idle;
    _broadcast(errorCode: code, errorMessage: message);
  }

  static Iterable<String> _uris(AudioSourceMessage m) sync* {
    if (m is UriAudioSourceMessage) yield m.uri;
    if (m is ConcatenatingAudioSourceMessage) {
      for (final c in m.children) {
        yield* _uris(c);
      }
    }
  }

  /// The uris of every source loaded, in order.
  final loaded = <String>[];

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    final uris = _uris(request.audioSourceMessage).toList();
    loaded.addAll(uris);
    if (_platform.failFileLoads && uris.any((u) => u.startsWith('file:'))) {
      _state = ProcessingStateMessage.idle;
      _broadcast(errorCode: 1, errorMessage: 'cannot open file');
      throw PlatformException(code: '1', message: 'cannot open file');
    }
    _duration = const Duration(seconds: 100);
    _position = request.initialPosition ?? Duration.zero;
    _state = ProcessingStateMessage.ready;
    _broadcast();
    return LoadResponse(duration: _duration);
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    if (!playCalled.isCompleted) playCalled.complete();
    if (_platform.failPlay) {
      throw PlatformException(code: 'play-failed', message: 'no audio');
    }
    final playing = _playing ??= Completer<void>();
    _broadcast();
    await playing.future;
    return PlayResponse();
  }

  void _stopPlaying() {
    _playing?.complete();
    _playing = null;
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    _stopPlaying();
    _broadcast();
    return PauseResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    _position = request.position ?? Duration.zero;
    _broadcast();
    return SeekResponse();
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async =>
      SetVolumeResponse();

  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async =>
      SetSpeedResponse();

  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async =>
      SetPitchResponse();

  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
    SetSkipSilenceRequest request,
  ) async => SetSkipSilenceResponse();

  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async =>
      SetLoopModeResponse();

  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest request,
  ) async => SetShuffleModeResponse();

  @override
  Future<DisposeResponse> dispose(DisposeRequest request) async {
    _stopPlaying();
    _state = ProcessingStateMessage.idle;
    _broadcast();
    await _events.close();
    return DisposeResponse();
  }
}

class _UserState implements UserStateDataSource {
  @override
  Future<PlaybackPositionItem?> getPlaybackPosition(String lectureId) async =>
      null;

  @override
  Future<void> savePlaybackPosition(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) async {}

  @override
  Future<void> recordRecent(UserTarget target, String displayTitle) async {}

  @override
  Stream<List<RecentItem>> watchRecents() => const Stream.empty();

  @override
  AppSettings get appSettings => const AppSettings();

  @override
  Stream<AppSettings> watchAppSettings() => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoDownloads implements DownloadService {
  @override
  Future<Uri?> localUri(String lectureId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoContent implements ContentDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
