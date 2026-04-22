import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

import '../test_keys.dart';

class ContentErrorWidget extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  const ContentErrorWidget({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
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
              'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Error - with retry')
Widget previewContentErrorWithRetry() => ContentErrorWidget(
  error: 'Failed to load content',
  onRetry: () {},
);

@Preview(name: 'Error - no retry')
Widget previewContentErrorNoRetry() =>
    const ContentErrorWidget(error: 'Something went wrong');
