import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import 'contents_list.dart';
import 'contents_path.dart';
import 'library_providers.dart';

/// What a book, or a part of one, has in it.
class ContentsPage extends ConsumerWidget {
  const ContentsPage({super.key, required this.nodeId});

  final String nodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(textLibraryProvider).pathOfNode(nodeId);
    if (path.isEmpty) {
      return Material(child: Center(child: Text(context.l10n.notInLibrary)));
    }
    final theme = Theme.of(context);
    final node = path.last;
    return ContentsList(
      name: node.name,
      part: ChapterPick(
        name: node.name,
        keys: [...node.chapterKeys],
        partId: node.id,
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ContentsPath(path.sublist(0, path.length - 1)),
                Text(node.name, style: theme.textTheme.headlineSmall),
                if (node.otherName case final other?)
                  Text(
                    other,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          // With one chapter there is nothing to find one's way back to.
          if (node.chapterCount > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextResumeCards(
                keys: node.chapterKeys.toList(),
                within: node.name,
              ),
            ),
        ],
      ),
      nodes: node.nodes,
      chapters: node.chapters,
    );
  }
}
