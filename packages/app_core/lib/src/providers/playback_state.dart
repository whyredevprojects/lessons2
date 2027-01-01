import 'package:data_models/data_models.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../playback/class_parts.dart';
import '../playback/sleep_timer.dart';

part 'playback_state.freezed.dart';

@freezed
abstract class PlaybackState with _$PlaybackState {
  const factory PlaybackState({
    Lecture? currentLecture,
    @Default(false) bool isPlaying,
    @Default(Duration.zero) Duration position,
    @Default(Duration.zero) Duration duration,
    @Default(1.0) double speed,
    @Default(false) bool isLoading,
    String? error,

    /// The series [currentLecture] is played in, if any (what "next" means
    /// depends on it).
    String? seriesId,

    /// The version of [currentLecture]'s audio that is loaded; null for the
    /// original. A download can hold another than the one preferred.
    String? audioVersion,

    /// When playback is to pause by itself; null while no timer is set.
    SleepTimer? sleepTimer,

    /// The part being played, when it is parts of classes that play
    /// ([PlaybackNotifier.playParts]) and not whole ones. [currentLecture] is
    /// its class and [position] the place in that class.
    PlayingPart? part,
  }) = _PlaybackState;
}
