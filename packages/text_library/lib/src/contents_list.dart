import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';
import 'package:ui/ui.dart' show ListRow, Pickable, Picking, Picks;

import 'library.dart';
import 'library_providers.dart';
import 'library_route.dart';

/// [header], then the parts, then the chapters: numbered ones as a grid of
/// their numbers, since a book can have a hundred, the others by name. Those
/// no class reads are quieter, as in text_shell's contents.
class ContentsList extends ConsumerWidget {
  const ContentsList({
    super.key,
    this.name = '',
    this.part,
    required this.header,
    this.nodes = const [],
    this.chapters = const [],
  });

  /// What this is the contents of.
  final String name;

  /// The part it is, when it is one that something can be done with.
  final ChapterPick? part;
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
    final parts = {
      for (final n in nodes) _nodeId(n): n.chapterKeys,
      for (final c in [...named, ...numbered]) c.key: [c.key],
    };
    final nodeIds = {for (final n in nodes) _nodeId(n): n.id};
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Picking(
        actions: chapterPickActions(
          context,
          ref,
          name: name,
          ids: [...parts.keys],
          keysOf: (id) => parts[id]!,
          partIdOf: (id) => nodeIds[id],
        ),
        builder: (context, picks) => LayoutBuilder(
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
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: ContentsActions(part: part, picks: picks),
                        ),
                      ),
                      SliverList.builder(
                        itemCount: nodes.length,
                        itemBuilder: (context, i) => ListRow(
                          last: i == nodes.length - 1 && named.isEmpty,
                          child: Pickable(
                            picks: picks,
                            id: _nodeId(nodes[i]),
                            title: nodes[i].name,
                            subtitle: context.l10n.chapterCount(
                              nodes[i].chapterCount,
                            ),
                            child: _NodeTile(nodes[i]),
                          ),
                        ),
                      ),
                      SliverList.builder(
                        itemCount: named.length,
                        itemBuilder: (context, i) => ListRow(
                          last: i == named.length - 1,
                          child: Pickable(
                            picks: picks,
                            id: named[i].key,
                            title: named[i].name,
                            child: _ChapterTile(
                              named[i],
                              classes(named[i].key),
                              bookHasClasses: bookHasClasses,
                            ),
                          ),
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
                            picks: picks,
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
      ),
    );
  }
}

/// Apart from the chapters' keys.
String _nodeId(ContentsNode node) => 'part:${node.id}';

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
  const _NumberCard(
    this.chapter,
    this.classes, {
    required this.bookHasClasses,
    this.picks,
  });

  final ContentsChapter chapter;
  final int classes;
  final bool bookHasClasses;
  final Picks? picks;

  @override
  Widget build(BuildContext context) {
    final quiet = bookHasClasses && classes == 0;
    final card = quiet ? Card.outlined : Card.filled;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final picks = this.picks;
    final picking = picks != null && picks.active;
    final picked = picking && picks.has(chapter.key);
    void tap() =>
        picking ? picks.toggle(chapter.key) : _openChapter(context, chapter);
    return Semantics(
      button: true,
      label: classes > 0
          ? '${chapter.name}, ${context.l10n.classCount(classes)}'
          : quiet
          ? '${chapter.name}, ${context.l10n.noClasses}'
          : chapter.name,
      excludeSemantics: true,
      checked: picking ? picked : null,
      onTap: tap,
      onLongPress: picks == null ? null : () => picks.start(chapter.key),
      child: card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: picked ? theme.colorScheme.primaryContainer : null,
        child: InkWell(
          onTap: tap,
          onLongPress: picks == null ? null : () => picks.start(chapter.key),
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
