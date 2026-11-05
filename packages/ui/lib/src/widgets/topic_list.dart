import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';

/// A class's topics with their start times; the one under way is marked.
/// Tapping a topic calls [onSelect] with its start.
class TopicList extends StatelessWidget {
  const TopicList({
    super.key,
    required this.topics,
    this.currentIndex,
    required this.onSelect,
  });

  final LectureTopics topics;
  final int? currentIndex;
  final ValueChanged<Duration> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = topics.note;
    return ListView.builder(
      shrinkWrap: true,
      itemCount: topics.topics.length + (note == null ? 0 : 1),
      itemBuilder: (context, i) {
        if (note != null && i == topics.topics.length) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Text(note, style: theme.textTheme.bodySmall),
          );
        }
        final t = topics.topics[i];
        final current = i == currentIndex;
        return ListTile(
          dense: true,
          selected: current,
          selectedTileColor: theme.colorScheme.secondaryContainer.withValues(
            alpha: 0.5,
          ),
          leading: Text(
            clockTime(t.start),
            style: theme.textTheme.bodySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          title: Text(t.title),
          onTap: () => onSelect(t.start),
        );
      },
    );
  }
}

/// 75 s -> "1:15", 3725 s -> "1:02:05".
String clockTime(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final ss = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$ss' : '$m:$ss';
}
