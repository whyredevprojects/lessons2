import 'package:data_models/data_models.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'playback_state.freezed.dart';

@freezed
abstract class PlaybackState with _$PlaybackState {
  const factory PlaybackState({
    Lecture? currentLecture,
    MediaRepresentation? currentMedia,
    @Default(false) bool isPlaying,
    @Default(Duration.zero) Duration position,
    @Default(Duration.zero) Duration duration,
    @Default(1.0) double speed,
    @Default(false) bool isLoading,
    String? error,

    /// The series [currentLecture] is played in, if any (what "next" means
    /// depends on it).
    String? seriesId,
  }) = _PlaybackState;
}
