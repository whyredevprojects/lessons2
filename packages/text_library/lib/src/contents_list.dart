import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import 'library.dart';
import 'library_providers.dart';
import 'library_route.dart';

/// [header], then the parts, then the chapters: numbered ones as a grid of
/// their numbers, since a book can have a hundred, the others by name. Those
/// no class reads are quieter, as in text_shell's contents.
class ContentsList extends ConsumerWidget {
  const ContentsList({
    super.key,
    required this.header,
    this.nodes = const [],
    this.chapters = const [],
  });

  final Widget header;
  final List<ContentsNode> nodes;
  final List<ContentsChapter> chapters;

  static const _maxWidth = 720.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(chapterClassCountProvider);
    // In a book without any classes, quieter chapters would say nothing.
    final bookHasClasses =
        chapters.isNotEmpty &&
        ref
            .watch(textLibraryProvider)
            .chaptersOfBookOf(chapters.first.key)
            .any((key) => classes(key) > 0);
    final numbered = [
      for (final c in chapters)
        if (c.number != null) c,
    ];
    final named = [
      for (final c in chapters)
        if (c.number == null) c,
    ];
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.maxWidth > _maxWidth
              ? (box.maxWidth - _maxWidth) / 2
              : 0.0;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(child: header),
                    SliverList.builder(
                      itemCount: nodes.length,
                      itemBuilder: (context, i) => _NodeTile(nodes[i]),
                    ),
                    SliverList.builder(
                      itemCount: named.length,
                      itemBuilder: (context, i) => _ChapterTile(
                        named[i],
                        classes(named[i].key),
                        bookHasClasses: bookHasClasses,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 96,
                              mainAxisExtent: 72,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemCount: numbered.length,
                        itemBuilder: (context, i) => _NumberCard(
                          numbered[i],
                          classes(numbered[i].key),
                          bookHasClasses: bookHasClasses,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

void _openChapter(BuildContext context, ContentsChapter chapter) =>
    // Over this page, so that Back comes back to it.
    context.push(TextRoutes.chapter(chapter.key));

/// [name] kept from reordering what stands beside it, whichever way it runs.
String? _isolated(String? name) => name == null ? null : '\u2068$name\u2069';

class _NodeTile extends StatelessWidget {
  const _NodeTile(this.node);

  final ContentsNode node;

  @override
  Widget build(BuildContext context) {
    final count = node.chapterCount;
    return ListTile(
      leading: const Icon(Icons.menu_book_outlined),
      title: Text(node.name),
      subtitle: Text(
        [
          ?_isolated(node.otherName),
          context.l10n.chapterCount(count),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(contentsLocation(node.id)),
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile(
    this.chapter,
    this.classes, {
    required this.bookHasClasses,
  });

  final ContentsChapter chapter;
  final int classes;
  final bool bookHasClasses;

  @override
  Widget build(BuildContext context) {
    final quiet = bookHasClasses && classes == 0;
    final about = [
      ?_isolated(chapter.otherName),
      if (classes > 0) context.l10n.classCount(classes),
    ].join(' · ');
    return ListTile(
      leading: const Icon(Icons.article_outlined),
      title: Text(
        chapter.name,
        semanticsLabel: quiet
            ? '${chapter.name}, ${context.l10n.noClasses}'
            : null,
        style: quiet
            ? TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)
            : null,
      ),
      subtitle: about.isEmpty ? null : Text(about),
      onTap: () => _openChapter(context, chapter),
    );
  }
}

class _NumberCard extends StatelessWidget {
  const _NumberCard(this.chapter, this.classes, {required this.bookHasClasses});

  final ContentsChapter chapter;
  final int classes;
  final bool bookHasClasses;

  @override
  Widget build(BuildContext context) {
    final quiet = bookHasClasses && classes == 0;
    final card = quiet ? Card.outlined : Card.filled;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: classes > 0
          ? '${chapter.name}, ${context.l10n.classCount(classes)}'
          : quiet
          ? '${chapter.name}, ${context.l10n.noClasses}'
          : chapter.name,
      excludeSemantics: true,
      onTap: () => _openChapter(context, chapter),
      child: card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openChapter(context, chapter),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${chapter.number}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: quiet ? muted : null,
                ),
              ),
              if (classes > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    Icon(Icons.headphones_outlined, size: 13, color: muted),
                    Text(
                      '$classes',
                      style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
