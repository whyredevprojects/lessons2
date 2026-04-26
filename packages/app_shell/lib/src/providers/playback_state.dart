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
    Duration? duration,
    @Default(1.0) double speed,
    @Default(false) bool isLoading,
    String? error,
    @Default(<UserTarget>[]) List<UserTarget> breadcrumbTargets,
  }) = _PlaybackState;
}
