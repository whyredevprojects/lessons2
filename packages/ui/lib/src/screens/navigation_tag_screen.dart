import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';

class NavigationTagScreen extends StatelessWidget {
  final List<NavigationChild> children;
  final ValueChanged<NavigationChild> onChildTapped;

  const NavigationTagScreen({
    super.key,
    required this.children,
    required this.onChildTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const Center(child: Text('No content available'));
    }

    return ListView.builder(
      itemCount: children.length,
      itemBuilder: (context, index) {
        final child = children[index];
        return _NavigationChildTile(
          child: child,
          onTap: () => onChildTapped(child),
        );
      },
    );
  }
}

class _NavigationChildTile extends StatelessWidget {
  final NavigationChild child;
  final VoidCallback onTap;

  const _NavigationChildTile({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return switch (child) {
      SubTagChild(:final tag) => ListTile(
        leading: const Icon(Icons.folder_outlined),
        title: Text(tag.title),
        subtitle:
            tag.description != null
                ? Text(
                  tag.description!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
                : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      LectureChild(:final lecture) => ListTile(
        leading: const Icon(Icons.play_circle_outline),
        title: Text(lecture.title),
        subtitle: Text(_formatDuration(lecture.durationSeconds)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
      SeriesChild(:final series) => ListTile(
        leading: const Icon(Icons.playlist_play),
        title: Text(series.title),
        subtitle: Text('${series.lectureRefs.length} parts'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    };
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      return '${hours}h ${mins}m';
    }
    return '${minutes}m';
  }
}
