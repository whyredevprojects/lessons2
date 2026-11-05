import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../router/downloads_route.dart';

/// The Downloads app-bar action, on every page of a shell: opens the
/// Downloads page over the shell, with a count while downloads run.
/// Nothing on web (no managed downloads).
class DownloadsAction extends ConsumerWidget {
  const DownloadsAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(downloadsSupportedProvider)) return const SizedBox.shrink();
    final active = ref.watch(activeDownloadCountProvider);
    return IconButton(
      key: TestKeys.downloadsAction,
      tooltip: active == 0 ? 'Downloads' : 'Downloads ($active in progress)',
      icon: Badge.count(
        count: active,
        isLabelVisible: active > 0,
        child: const Icon(Icons.download_for_offline_outlined),
      ),
      onPressed: () => openDownloads(GoRouter.of(context)),
    );
  }
}

/// Opens the Downloads page over the shell, unless it is open already (the
/// snackbar's View stays on screen over it).
void openDownloads(GoRouter router) {
  if (router.state.uri.path.startsWith(downloadsPath)) return;
  router.push(downloadsPath);
}

/// [DownloadButton]'s state for a download [record].
DownloadStatus downloadStatusOf(DownloadedLecture? record) => switch (record) {
  null => DownloadStatus.notDownloaded,
  final r when r.isInProgress => DownloadStatus.downloading,
  _ => DownloadStatus.downloaded,
};

/// A row's download mark: null when not downloaded.
DownloadStatus? downloadMarkOf(DownloadedLecture? record) =>
    record == null ? null : downloadStatusOf(record);

/// [DownloadButton] bound to class [lectureId]'s download. [lecture] is
/// loaded from the catalog when not given (the reader knows only ids).
class LectureDownloadButton extends ConsumerWidget {
  const LectureDownloadButton({
    super.key,
    required this.lectureId,
    this.lecture,
    this.title,
  });

  final String lectureId;
  final Lecture? lecture;
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(
      downloadIndexProvider.select((index) => index[lectureId]),
    );
    final service = ref.watch(downloadServiceProvider);
    return DownloadButton(
      status: downloadStatusOf(record),
      progress: record?.progress ?? 0,
      title: title ?? lecture?.title,
      onDownload: () async {
        final messenger = ScaffoldMessenger.maybeOf(context);
        try {
          final l =
              lecture ??
              await ref.read(contentDataSourceProvider).getLecture(lectureId);
          if (l.playableMedia == null) throw StateError('no media');
          await service.download(l);
        } on Object {
          messenger?.showSnackBar(
            const SnackBar(content: Text("Couldn't download this class")),
          );
        }
      },
      onCancel: () => service.cancel(lectureId),
      onDelete: () => service.delete(lectureId),
    );
  }
}

/// [BulkDownloadBar] bound to the downloads of [items]: Download (asking
/// first above [kBulkConfirmAbove], at most [kBulkDownloadCap] at a time),
/// Cancel, Remove all (asks first). [lectureFor] loads a class to download.
/// Show it only where `downloadsSupportedProvider` is true.
class GroupDownloadBar extends ConsumerWidget {
  const GroupDownloadBar({
    super.key,
    required this.title,
    required this.items,
    required this.lectureFor,
    this.caveat,
    this.announce = true,
  });

  final String title;
  final List<DownloadItem> items;
  final Future<Lecture?> Function(String id) lectureFor;
  final String? caveat;

  /// Show a "Downloading N classes" snackbar when a download starts.
  final bool announce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(
      downloadIndexProvider.select((index) => summarizeDownloads(items, index)),
    );
    final service = ref.watch(downloadServiceProvider);
    final ids = [for (final i in items) i.id];
    return BulkDownloadBar(
      title: title,
      total: summary.total,
      downloaded: summary.downloaded,
      downloading: summary.downloading,
      remainingSeconds: summary.remainingSeconds,
      caveat: caveat,
      cap: kBulkDownloadCap,
      onDownload:
          () => startBulkDownload(
            context,
            ref,
            items: items,
            lectureFor: lectureFor,
            caveat: caveat,
            announce: announce,
          ),
      onCancel:
          () => cancelDownloads(service, ids, ref.read(downloadIndexProvider)),
      onRemove: () async {
        final index = ref.read(downloadIndexProvider);
        if (!await confirmRemoveDownloads(context, summary.downloaded)) return;
        await removeDownloads(service, ids, index);
      },
    );
  }
}

/// Downloads the classes of [items] not downloaded yet: the first
/// [kBulkDownloadCap] of them, asking first when that is more than
/// [kBulkConfirmAbove]. [lectureFor] loads each class.
Future<void> startBulkDownload(
  BuildContext context,
  WidgetRef ref, {
  required List<DownloadItem> items,
  required Future<Lecture?> Function(String id) lectureFor,
  String? caveat,
  bool announce = true,
}) async {
  final service = ref.read(downloadServiceProvider);
  final summary = summarizeDownloads(items, ref.read(downloadIndexProvider));
  final pending = summary.toDownload;
  if (pending.isEmpty) return;
  final batch = pending.take(kBulkDownloadCap).toList();
  final messenger = ScaffoldMessenger.maybeOf(context);
  final router = GoRouter.maybeOf(context);
  if (batch.length > kBulkConfirmAbove) {
    final lengths = {for (final i in items) i.id: i.durationSeconds};
    final seconds = batch.fold<num>(0, (s, id) => s + (lengths[id] ?? 0));
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Download ${batch.length} classes?'),
            content: Text(
              [
                if (pending.length > batch.length)
                  '${pending.length} classes here aren\'t downloaded yet. '
                      'This downloads the first ${batch.length}; download the '
                      'rest afterwards.',
                if (seconds > 0) 'About ${formatLength(seconds)} of audio.',
                if (caveat != null) caveat,
              ].join('\n\n'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Download'),
              ),
            ],
          ),
    );
    if (ok != true) return;
  }
  final queued = await queueDownloads(service, batch, lectureFor);
  if (!announce || messenger == null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        queued == 0
            ? "Couldn't start the downloads"
            : queued == 1
            ? 'Downloading 1 class'
            : 'Downloading $queued classes',
      ),
      action:
          queued == 0 || router == null
              ? null
              : SnackBarAction(
                label: 'View',
                onPressed: () => openDownloads(router),
              ),
    ),
  );
}

/// Asks before removing [count] downloaded classes. True when confirmed.
Future<bool> confirmRemoveDownloads(BuildContext context, int count) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: Text(
            count == 1 ? 'Remove 1 download?' : 'Remove $count downloads?',
          ),
          content: const Text(
            'The files are deleted from this device. You can still stream the '
            'classes, or download them again.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Remove'),
            ),
          ],
        ),
  );
  return confirmed ?? false;
}
