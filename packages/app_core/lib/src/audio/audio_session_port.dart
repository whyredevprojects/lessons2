import 'dart:async';

enum AudioInterruption { begin, endShouldResume, endShouldNotResume }

/// Narrow port for audio-session-level events.
/// Production wraps [audio_session]; tests bind a fake with controllers.
abstract interface class AudioSessionPort {
  Stream<AudioInterruption> get interruptionStream;
  Stream<void> get becomingNoisyStream;

  Future<void> configure();
  Future<void> setActive(bool active);
  Future<void> dispose();
}
