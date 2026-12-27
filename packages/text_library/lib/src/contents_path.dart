import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import 'library.dart';
import 'library_providers.dart';
import 'library_route.dart';

/// The way down to a page, each step a link: the library, then [nodes].
class ContentsPath extends StatelessWidget {
  const ContentsPath(this.nodes, {super.key});

  final List<ContentsNode> nodes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget step(String name, String location) => InkWell(
      onTap: () => context.go(location),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          directed(name),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
    // Over a book's right-to-left text, still the interface's way.
    return InterfaceDirection(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          step(context.l10n.library, TextRoutes.home),
          for (final node in nodes) ...[
            Icon(
              Icons.chevron_right,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            step(node.name, contentsLocation(node.id)),
          ],
        ],
      ),
    );
  }
}

/// [ContentsPath] to a chapter, for the app's `TextLayout` to put over its
/// text.
class ChapterPath extends ConsumerWidget {
  const ChapterPath(this.chapterKey, {super.key});

  final String chapterKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ContentsPath(ref.watch(textLibraryProvider).pathOfChapter(chapterKey));
}
