import 'dart:math';

import 'package:offline/offline.dart';

/// How many classes after the current one to download automatically: the
/// look-ahead setting, capped so the current class and those after it fit
/// in what is kept ([maxKept] includes the current class).
int effectiveLookAhead(int lookAhead, int maxKept) =>
    max(0, min(lookAhead, maxKept - 1));

/// The automatic downloads to remove so at most [maxKept] are kept once
/// [incoming] new ones are added.
///
/// Every automatic record counts, in progress or not; only the user's are
/// left out (never counted, never removed). Classes in [protectedIds] (the
/// class playing and those due next) are never removed. Finished downloads
/// go first: classes already completed, then the least recently used. Then
/// downloads still waiting to start (no progress yet; on cellular with
/// Wi-Fi only they would otherwise pile up past [maxKept]), least recently
/// used first. A download already under way is never removed, so the count
/// may stay over [maxKept] until a later run.
List<String> idsToEvict({
  required Iterable<DownloadedLecture> records,
  required Set<String> protectedIds,
  required Set<String> completedIds,
  required int maxKept,
  int incoming = 0,
}) {
  final auto = [
    for (final r in records)
      if (r.isAuto) r,
  ];
  final excess = auto.length + incoming - maxKept;
  if (excess <= 0) return const [];
  DateTime used(DownloadedLecture r) => r.lastUsedAt ?? r.downloadedAt;
  final finished =
      [
        for (final r in auto)
          if (r.isFinished && !protectedIds.contains(r.lectureId)) r,
      ]..sort((a, b) {
        final aDone = completedIds.contains(a.lectureId);
        final bDone = completedIds.contains(b.lectureId);
        if (aDone != bDone) return aDone ? -1 : 1;
        return used(a).compareTo(used(b));
      });
  final waiting = [
    for (final r in auto)
      if (r.isInProgress &&
          (r.progress ?? 0) <= 0 &&
          !protectedIds.contains(r.lectureId))
        r,
  ]..sort((a, b) => used(a).compareTo(used(b)));
  return [
    for (final r in [...finished, ...waiting].take(excess)) r.lectureId,
  ];
}
