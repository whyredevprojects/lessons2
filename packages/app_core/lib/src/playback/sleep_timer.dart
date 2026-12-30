import 'package:clock/clock.dart';

/// When playback is to pause by itself ([PlaybackState.sleepTimer]).
sealed class SleepTimer {
  const SleepTimer();
}

/// At [deadline], by the clock: the same moment whatever the playback speed,
/// and however long the class is paused meanwhile.
final class SleepAt extends SleepTimer {
  const SleepAt(this.deadline);

  final DateTime deadline;

  static const _minute = Duration(minutes: 1);

  Duration get left => deadline.difference(clock.now());

  bool get isDue => left <= Duration.zero;

  /// What is left, as shown: rounded up, and never less than one.
  int get minutesLeft {
    final minutes = (left.inMicroseconds / _minute.inMicroseconds).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  /// Until [minutesLeft] changes.
  Duration get untilNextMinute => left - _minute * (minutesLeft - 1);

  @override
  bool operator ==(Object other) =>
      other is SleepAt && other.deadline == deadline;

  @override
  int get hashCode => deadline.hashCode;
}

/// When the class loaded ends, whichever it is by then.
final class SleepAtClassEnd extends SleepTimer {
  const SleepAtClassEnd();
}
