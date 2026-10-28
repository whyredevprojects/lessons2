import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_target.dart';

part 'user_state.freezed.dart';

@freezed
abstract class FavoriteItem with _$FavoriteItem {
  const factory FavoriteItem({
    required String targetKey,
    required String title,
    required DateTime savedAt,
  }) = _FavoriteItem;

  const FavoriteItem._();

  factory FavoriteItem.of({
    required UserTarget target,
    required String title,
    required DateTime savedAt,
  }) => FavoriteItem(targetKey: target.key, title: title, savedAt: savedAt);

  UserTarget get target => UserTarget.parseKey(targetKey);
}

@freezed
abstract class RecentItem with _$RecentItem {
  const factory RecentItem({
    required String targetKey,
    required String title,
    required DateTime playedAt,
  }) = _RecentItem;

  const RecentItem._();

  factory RecentItem.of({
    required UserTarget target,
    required String title,
    required DateTime playedAt,
  }) => RecentItem(targetKey: target.key, title: title, playedAt: playedAt);

  UserTarget get target => UserTarget.parseKey(targetKey);
}

@freezed
abstract class PlaybackPositionItem with _$PlaybackPositionItem {
  const factory PlaybackPositionItem({
    required String lectureId,
    required Duration position,

    /// The lecture's total length; [Duration.zero] when unknown. Records saved
    /// while this field was nullable have no value and read back as zero.
    @Default(Duration.zero) Duration duration,
    required DateTime updatedAt,
  }) = _PlaybackPositionItem;

  const PlaybackPositionItem._();
}

@freezed
abstract class CompletionItem with _$CompletionItem {
  const factory CompletionItem({
    required String lectureId,
    required DateTime completedAt,

    /// The lecture's total length (seconds) at the time of completion — not seconds actually listened.
    @Default(0) int durationSeconds,
  }) = _CompletionItem;
}
