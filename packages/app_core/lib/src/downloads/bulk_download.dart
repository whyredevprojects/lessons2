import 'package:data_models/data_models.dart';
import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:offline/offline.dart';

import '../providers/offline_providers.dart';

/// The most classes one bulk action queues. A section or series with more
/// downloads the first [kBulkDownloadCap] not yet downloaded (in list
/// order); its action then offers the next ones.
const kBulkDownloadCap = 50;

/// A bulk action queueing more than this many classes asks first.
const kBulkConfirmAbove = 5;

/// A class a bulk action covers: its id and length. Enough to summarise a
/// group without loading each [Lecture] (the reader only has its chapter's
/// class list).
typedef DownloadItem = ({String id, num durationSeconds});

/// The download state of a group of classes (a section's direct classes, a
/// series, a teacher's classes on a chapter).
@immutable
class DownloadSummary {
  const DownloadSummary({
    required this.total,
    required this.downloaded,
    required this.downloading,
    required this.toDownload,
    required this.remainingSeconds,
  });

  /// Classes in the group.
  final int total;

  /// Finished downloads.
  final int downloaded;

  /// Queued or running downloads.
  final int downloading;

  /// Ids with no download yet, in the group's order.
  final List<String> toDownload;

  /// Length of the [toDownload] classes.
  final int remainingSeconds;

  bool get allDownloaded => total > 0 && downloaded == total;
  bool get isDownloading => downloading > 0;

  /// Whether any class has a download record (finished or in progress).
  bool get hasAny => downloaded + downloading > 0;

  @override
  bool operator ==(Object other) =>
      other is DownloadSummary &&
      other.total == total &&
      other.downloaded == downloaded &&
      other.downloading == downloading &&
      other.remainingSeconds == remainingSeconds &&
      listEquals(other.toDownload, toDownload);

  @override
  int get hashCode => Object.hash(
    total,
    downloaded,
    downloading,
    remainingSeconds,
    Object.hashAll(toDownload),
  );
}

/// Summarises [items] against the download records in [index]
/// (`downloadIndexProvider`).
DownloadSummary summarizeDownloads(
  Iterable<DownloadItem> items,
  Map<String, DownloadedLecture> index,
) {
  var total = 0, downloaded = 0, downloading = 0;
  num remaining = 0;
  final toDownload = <String>[];
  for (final item in items) {
    total++;
    final record = index[item.id];
    if (record == null) {
      toDownload.add(item.id);
      remaining += item.durationSeconds;
    } else if (record.isInProgress) {
      downloading++;
    } else {
      downloaded++;
    }
  }
  return DownloadSummary(
    total: total,
    downloaded: downloaded,
    downloading: downloading,
    toDownload: List.unmodifiable(toDownload),
    remainingSeconds: remaining.round(),
  );
}

/// The [DownloadItem]s of [lectures].
List<DownloadItem> downloadItemsOf(Iterable<Lecture> lectures) => [
  for (final l in lectures) (id: l.id, durationSeconds: l.durationSeconds),
];

/// Queues the classes [ids] one after another (the downloader runs them in
/// its own queue). [lectureFor] loads each; classes it can't load (null or
/// throws) or that have no media are skipped. Returns how many were queued.
Future<int> queueDownloads(
  DownloadService service,
  Iterable<String> ids,
  Future<Lecture?> Function(String id) lectureFor,
) async {
  var queued = 0;
  for (final id in ids) {
    final Lecture? lecture;
    try {
      lecture = await lectureFor(id);
    } on Object {
      continue;
    }
    if (lecture == null || lecture.representations.isEmpty) continue;
    await service.download(lecture);
    queued++;
  }
  return queued;
}

/// Cancels the in-progress downloads among [ids].
Future<void> cancelDownloads(
  DownloadService service,
  Iterable<String> ids,
  Map<String, DownloadedLecture> index,
) async {
  for (final id in ids) {
    if (index[id]?.isInProgress ?? false) await service.cancel(id);
  }
}

/// Removes the downloads among [ids]: deletes finished files and cancels
/// those in progress.
Future<void> removeDownloads(
  DownloadService service,
  Iterable<String> ids,
  Map<String, DownloadedLecture> index,
) async {
  for (final id in ids) {
    final record = index[id];
    if (record == null) continue;
    if (record.isInProgress) {
      await service.cancel(id);
    } else {
      await service.delete(id);
    }
  }
}
