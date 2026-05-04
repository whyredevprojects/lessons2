import 'dart:async';

import 'package:audio_session/audio_session.dart';

import 'audio_session_port.dart';

class RealAudioSessionPort implements AudioSessionPort {
  final _interruptions = StreamController<AudioInterruption>.broadcast();
  final _becomingNoisy = StreamController<void>.broadcast();
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;

  @override
  Stream<AudioInterruption> get interruptionStream => _interruptions.stream;

  @override
  Stream<void> get becomingNoisyStream => _becomingNoisy.stream;

  @override
  Future<void> configure() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    _interruptionSub = session.interruptionEventStream.listen((e) {
      if (e.begin) {
        _interruptions.add(AudioInterruption.begin);
      } else {
        final resume =
            e.type == AudioInterruptionType.pause ||
            e.type == AudioInterruptionType.duck;
        _interruptions.add(
          resume
              ? AudioInterruption.endShouldResume
              : AudioInterruption.endShouldNotResume,
        );
      }
    });
    _noisySub = session.becomingNoisyEventStream.listen((_) {
      _becomingNoisy.add(null);
    });
  }

  @override
  Future<void> setActive(bool active) async {
    final session = await AudioSession.instance;
    await session.setActive(active);
  }

  @override
  Future<void> dispose() async {
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    await _interruptions.close();
    await _becomingNoisy.close();
  }
}
