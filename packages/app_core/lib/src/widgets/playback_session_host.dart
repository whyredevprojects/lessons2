import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../downloads/auto_download_controller.dart';
import '../providers/playback_providers.dart';

/// The playback session every shell mounts around its scaffold: after the
/// first frame it brings back the last class (paused where it stopped,
/// [PlaybackNotifier.restoreLast]), and while mounted it keeps automatic
/// downloads ([AutoDownloadController]) running.
///
/// [beforeRestore] runs in the same post-frame callback, just before the
/// restore, for shell state the restored class should see (e.g. the text
/// shell's followed chapter).
class PlaybackSessionHost extends ConsumerStatefulWidget {
  const PlaybackSessionHost({
    super.key,
    required this.child,
    this.beforeRestore,
  });

  final Widget child;
  final void Function(WidgetRef ref)? beforeRestore;

  @override
  ConsumerState<PlaybackSessionHost> createState() =>
      _PlaybackSessionHostState();
}

class _PlaybackSessionHostState extends ConsumerState<PlaybackSessionHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.beforeRestore?.call(ref);
      ref.read(playbackProvider.notifier).restoreLast();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Keeps automatic downloads running (a one-off read would let them go
    // idle); they start with the session, next to restoreLast().
    ref.listen(autoDownloadControllerProvider, (_, __) {});
    return widget.child;
  }
}
