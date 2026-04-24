import 'package:freezed_annotation/freezed_annotation.dart';

import 'breadcrumb_ref.dart';
import 'user_target.dart';

part 'user_state.freezed.dart';

@freezed
abstract class FavoriteItem with _$FavoriteItem {
  const factory FavoriteItem({
    required String targetKey,
    required String title,
    required DateTime savedAt,
    @Default(<BreadcrumbRef>[]) List<BreadcrumbRef> breadcrumbs,
  }) = _FavoriteItem;

  const FavoriteItem._();

  factory FavoriteItem.of({
    required UserTarget target,
    required String title,
    required DateTime savedAt,
    List<BreadcrumbRef> breadcrumbs = const [],
  }) =>
      FavoriteItem(
        targetKey: target.key,
        title: title,
        savedAt: savedAt,
        breadcrumbs: breadcrumbs,
      );

  UserTarget get target => UserTarget.parseKey(targetKey);
}

@freezed
abstract class RecentItem with _$RecentItem {
  const factory RecentItem({
    required String targetKey,
    required String title,
    required DateTime playedAt,
    @Default(<BreadcrumbRef>[]) List<BreadcrumbRef> breadcrumbs,
  }) = _RecentItem;

  const RecentItem._();

  factory RecentItem.of({
    required UserTarget target,
    required String title,
    required DateTime playedAt,
    List<BreadcrumbRef> breadcrumbs = const [],
  }) =>
      RecentItem(
        targetKey: target.key,
        title: title,
        playedAt: playedAt,
        breadcrumbs: breadcrumbs,
      );

  UserTarget get target => UserTarget.parseKey(targetKey);
}

@freezed
abstract class PlaybackPositionItem with _$PlaybackPositionItem {
  const factory PlaybackPositionItem({
    required String lectureId,
    required Duration position,
    Duration? duration,
    required DateTime updatedAt,
  }) = _PlaybackPositionItem;

  const PlaybackPositionItem._();
}
