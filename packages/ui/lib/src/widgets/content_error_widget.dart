import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';

import '../test_keys.dart';

class ContentErrorWidget extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  /// Extra actions rendered below the retry button. Pages can use this to
  /// offer remediation specific to the error (e.g. "Remove from favorites"
  /// when the lecture no longer exists).
  final List<Widget> actions;

  const ContentErrorWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final retryButton = onRetry == null
        ? null
        : FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retry),
          );
    final buttons = <Widget>[if (retryButton != null) retryButton, ...actions];

    return Center(
      key: TestKeys.contentError,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.somethingWrong,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            for (var i = 0; i < buttons.length; i++) ...[
              SizedBox(height: i == 0 ? 16 : 8),
              buttons[i],
            ],
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Error - with retry')
Widget previewContentErrorWithRetry() =>
    ContentErrorWidget(error: 'Failed to load content', onRetry: () {});

@Preview(name: 'Error - no retry')
Widget previewContentErrorNoRetry() =>
    const ContentErrorWidget(error: 'Something went wrong');

@Preview(name: 'Error - with actions')
Widget previewContentErrorWithActions() => ContentErrorWidget(
  error: 'Unknown lecture: lec_missing',
  onRetry: () {},
  actions: [
    OutlinedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.favorite_border),
      label: const Text('Remove from favorites'),
    ),
    OutlinedButton.icon(
      onPressed: () {},
      icon: const Icon(Icons.history),
      label: const Text('Remove from recents'),
    ),
  ],
);
