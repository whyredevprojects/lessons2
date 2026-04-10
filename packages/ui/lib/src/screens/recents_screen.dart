import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:ui/src/utils/responsive_utils.dart';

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

    return ContentConstraint(
      child: ListView.builder(
        itemCount: recents.length,
        itemBuilder: (context, index) {
          final item = recents[index];
          return ListTile(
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
