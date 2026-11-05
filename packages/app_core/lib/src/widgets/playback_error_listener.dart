import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/playback_providers.dart';

/// Watches [playbackProvider] and surfaces any newly-set `error` via a
/// `SnackBar`. Place once, high in the widget tree (above the router navigator)
/// so errors are visible regardless of which route is active.
class PlaybackErrorListener extends ConsumerWidget {
  final Widget child;

  const PlaybackErrorListener({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(playbackProvider, (previous, next) {
      final error = next.error;
      if (error == null || error == previous?.error) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    });
    return child;
  }
}
