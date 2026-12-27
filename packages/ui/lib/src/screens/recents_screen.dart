import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/src/utils/responsive_utils.dart';

import '../test_keys.dart';

class RecentsScreen extends StatelessWidget {
  final List<RecentItem> recents;
  final ValueChanged<RecentItem> onItemTapped;

  const RecentsScreen({
    super.key,
    required this.recents,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (recents.isEmpty) {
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
              context.l10n.noRecents,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.noRecentsDetail,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ContentConstraint(
      child: ListView.builder(
        itemCount: recents.length,
        itemBuilder: (context, index) {
          final item = recents[index];
          return ListTile(
            key: TestKeys.recentsItemTile(item.targetKey),
            leading: const Icon(Icons.history),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(_relativeTime(context.l10n, item.playedAt)),
            onTap: () => onItemTapped(item),
          );
        },
      ),
    );
  }
}

// Labels are computed at build time; they refresh only when the screen
// rebuilds for another reason — "Just now" / "2m ago" do not tick.
String _relativeTime(AppLocalizations l10n, DateTime playedAt) {
  final diff = DateTime.now().difference(playedAt);
  if (diff.inMinutes < 1) return l10n.justNow;
  if (diff.inHours < 1) return l10n.minutesAgo(diff.inMinutes);
  if (diff.inDays < 1) return l10n.hoursAgo(diff.inHours);
  if (diff.inDays == 1) return l10n.yesterday;
  if (diff.inDays < 7) return l10n.daysAgo(diff.inDays);
  if (diff.inDays < 30) return l10n.weeksAgo((diff.inDays / 7).floor());
  return '${playedAt.year}-${playedAt.month.toString().padLeft(2, '0')}-${playedAt.day.toString().padLeft(2, '0')}';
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
