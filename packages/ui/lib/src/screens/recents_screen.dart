import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class RecentsScreen extends StatelessWidget {
  final List<RecentItem> recents;
  final ValueChanged<RecentItem> onItemTapped;
  final bool showCloudBackupBanner;
  final VoidCallback? onBannerDismissed;
  final VoidCallback? onBannerLoginTapped;

  const RecentsScreen({
    super.key,
    required this.recents,
    required this.onItemTapped,
    this.showCloudBackupBanner = false,
    this.onBannerDismissed,
    this.onBannerLoginTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty && !showCloudBackupBanner) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'No recent lectures',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Lectures you play will appear here.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    final bannerCount = showCloudBackupBanner ? 1 : 0;
    return ContentConstraint(
      child: ListView.builder(
        itemCount: recents.length + bannerCount,
        itemBuilder: (context, index) {
          if (showCloudBackupBanner && index == 0) {
            return _CloudBackupBanner(
              onDismissed: onBannerDismissed,
              onLoginTapped: onBannerLoginTapped,
              message: 'Sign in to back up your listening history to the cloud.',
            );
          }
          final item = recents[index - bannerCount];
          return ListTile(
            key: TestKeys.recentsItemTile(item.targetKey),
            leading: const Icon(Icons.history),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => onItemTapped(item),
          );
        },
      ),
    );
  }
}

class _CloudBackupBanner extends StatelessWidget {
  final String message;
  final VoidCallback? onDismissed;
  final VoidCallback? onLoginTapped;

  const _CloudBackupBanner({
    required this.message,
    this.onDismissed,
    this.onLoginTapped,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(message, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: onLoginTapped,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Sign in'),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: onDismissed,
              tooltip: 'Dismiss',
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'RecentsScreen - empty')
Widget previewRecentsEmpty() =>
    RecentsScreen(recents: const [], onItemTapped: (_) {});

@Preview(name: 'RecentsScreen - with items')
Widget previewRecentsWithItems() => RecentsScreen(
  recents: [
    RecentItem.of(
      target: const UserTarget.lecture('lec1'),
      title: 'In the Beginning',
      playedAt: DateTime(2024, 3, 10),
    ),
    RecentItem.of(
      target: const UserTarget.lecture('lec3'),
      title: "Abraham's Journey",
      playedAt: DateTime(2024, 3, 9),
    ),
    RecentItem.of(
      target: const UserTarget.lecture('lec9'),
      title: 'The Seder Night',
      playedAt: DateTime(2024, 3, 8),
    ),
  ],
  onItemTapped: (_) {},
);
