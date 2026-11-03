import 'package:freezed_annotation/freezed_annotation.dart';

part 'progress_types.freezed.dart';

@freezed
abstract class TagProgressStats with _$TagProgressStats {
  const factory TagProgressStats({
    required String tagId,
    required int totalLectures,
    required int completedCount,
    required double percent,
    required Duration totalCompletedLength,
  }) = _TagProgressStats;
}

@freezed
abstract class ProgressSummary with _$ProgressSummary {
  const factory ProgressSummary({
    required int totalCompleted,
    required Duration totalCompletedLength,
  }) = _ProgressSummary;
}
