import 'package:app_services/app_services.dart';
import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../playback/position_rules.dart';
import 'infrastructure_providers.dart';

part 'playback_position_providers.g.dart';

@riverpod
Stream<PlaybackPositionItem?> playbackPosition(Ref ref, String lectureId) =>
    ref.watch(userStateDataSourceProvider).watchPlaybackPosition(lectureId);

/// Edits the saved position of a class that is not loaded, without touching
/// the player (a loaded class is moved through `PlaybackNotifier`).
@Riverpod(keepAlive: true)
SavedPositions savedPositions(Ref ref) =>
    SavedPositions(ref.watch(userStateDataSourceProvider));

class SavedPositions {
  SavedPositions(this._userState);

  final UserStateDataSource _userState;

  /// Moves [lectureId]'s saved position to [position] (of [duration]).
  Future<void> seek(
    String lectureId,
    Duration position, {
    required Duration duration,
  }) =>
      _userState.savePlaybackPosition(lectureId, position, duration: duration);

  /// Skips [lectureId] by [delta] from its saved position [from], clamped
  /// as [skipTarget] does to [total].
  Future<void> skip(
    String lectureId, {
    required Duration from,
    required Duration delta,
    required Duration total,
  }) => seek(lectureId, skipTarget(from, delta, total), duration: total);
}
