import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'app_data.dart';

/// [child], the open app, under a line on how much of the data is still to
/// come, so that whoever is about to be without internet knows. Nothing once
/// all is here.
class DownloadStrip extends StatelessWidget {
  const DownloadStrip({super.key, required this.progress, required this.child});

  final ValueListenable<DataProgress> progress;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: progress,
    child: child,
    builder: (context, now, child) {
      final shown = now.total > 0 || now.trouble != null;
      return Column(
        children: [
          if (shown) _strip(context, now),
          Expanded(
            key: const ValueKey('app'),
            child: MediaQuery.removePadding(
              context: context,
              removeTop: shown,
              child: child!,
            ),
          ),
        ],
      );
    },
  );

  Widget _strip(BuildContext context, DataProgress now) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final text = switch (now.trouble) {
      null => words.dataRest(
        NumberFormat.percentPattern(words.localeName).format(now.part ?? 0),
      ),
      DataTrouble.offline => words.dataRestOffline,
      DataTrouble.server => words.dataRestStopped,
      DataTrouble.noRoom => words.dataNoRoom,
      DataTrouble.oldApp => words.dataOldApp,
    };
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                text,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
            LinearProgressIndicator(value: now.part ?? 0, minHeight: 2),
          ],
        ),
      ),
    );
  }
}
