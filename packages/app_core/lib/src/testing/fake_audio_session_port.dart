import 'dart:async';

import '../audio/audio_session_port.dart';

/// No-op session port for tests. Streams exist but never emit unless the test
/// pushes to them via [emitInterruption] / [emitBecomingNoisy].
class FakeAudioSessionPort implements AudioSessionPort {
  final _interruptions = StreamController<AudioInterruption>.broadcast();
  final _noisy = StreamController<void>.broadcast();

  @override
  Stream<AudioInterruption> get interruptionStream => _interruptions.stream;
  @override
  Stream<void> get becomingNoisyStream => _noisy.stream;

  void emitInterruption(AudioInterruption i) => _interruptions.add(i);
  void emitBecomingNoisy() => _noisy.add(null);

  @override
  Future<void> configure() async {}

  @override
  Future<void> setActive(bool active) async {}

  @override
  Future<void> dispose() async {
    await _interruptions.close();
    await _noisy.close();
  }
}
