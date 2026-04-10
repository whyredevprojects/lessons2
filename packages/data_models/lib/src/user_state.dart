import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_target.dart';

part 'user_state.freezed.dart';

@freezed
class FavoriteItem with _$FavoriteItem {
  const factory FavoriteItem({
    required UserTarget target,
    required String title,
    required DateTime savedAt,
  }) = _FavoriteItem;
}

@freezed
class RecentItem with _$RecentItem {
  const factory RecentItem({
    required UserTarget target,
    required String title,
    required DateTime playedAt,
  }) = _RecentItem;
}
