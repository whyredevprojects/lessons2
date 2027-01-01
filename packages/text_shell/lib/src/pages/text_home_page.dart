import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:ui/ui.dart';

import '../home/home_providers.dart';
import '../home/home_widgets.dart';
import '../home/resume_cards.dart';
import '../plugin/chapters_action.dart';
import '../plugin/text_extension.dart';
import '../providers/text_providers.dart';
import '../router/text_routes.dart';
import '../text/chapter_lines.dart';

/// The book's home, where the app opens: "continue where you left off" (and
/// the class being listened to), then the contents.
///
/// Each chapter row reads its own chapter (for the summary and outline) and
/// alignment index (for the classes indicator) as it is built, so the list
/// paints from the chapter keys alone and chapters are parsed only as their
/// rows scroll into view.
class TextHomePage extends ConsumerStatefulWidget {
  const TextHomePage({super.key});

  @override
  ConsumerState<TextHomePage> createState() => _TextHomePageState();
}

class _TextHomePageState extends ConsumerState<TextHomePage> {
  /// Chapters whose outline is open. Kept here (not in the rows), so it
  /// survives rows scrolling out of the lazily built list.
  final _expanded = <String>{};

  static const _maxWidth = 720.0;

  @override
  Widget build(BuildContext context) {
    final keys = ref.watch(chapterKeysProvider);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: keys.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(
          error: e,
          onRetry: () => ref.invalidate(chapterKeysProvider),
        ),
        data: (keys) => keys.isEmpty
            ? Center(child: Text(context.l10n.noChapters))
            : _contents(context, keys),
      ),
    );
  }

  Widget _contents(BuildContext context, List<String> keys) {
    final theme = Theme.of(context);
    final title = ref.watch(textShellTitleProvider);
    final notice = ref.watch(homeNoticeProvider);
    List<Widget> header(Picks? picks) => [
      if (notice != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: notice,
        ),
      TextResumeCards(keys: keys),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              context.l10n.contents,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            ContentsActions(
              part: ChapterPick(name: title, keys: keys, partId: _wholeBook),
              picks: picks,
            ),
          ],
        ),
      ),
    ];
    return Picking(
      actions: chapterPickActions(
        context,
        ref,
        name: title,
        ids: keys,
        keysOf: (key) => [key],
      ),
      builder: (context, picks) {
        final top = header(picks);
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: top.length + keys.length,
              itemBuilder: (context, i) {
                if (i < top.length) return top[i];
                final index = i - top.length;
                final key = keys[index];
                return Pickable(
                  key: ValueKey(key),
                  picks: picks,
                  id: key,
                  title: ref.watch(chapterNameProvider)(key, index),
                  child: _ChapterRow(
                    chapterKey: key,
                    index: index,
                    expanded: _expanded.contains(key),
                    onToggle: () => setState(() {
                      if (!_expanded.remove(key)) _expanded.add(key);
                    }),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// The part that is all of a one-book text ([ChapterPick.partId]).
const _wholeBook = 'book';

class _ChapterRow extends ConsumerWidget {
  const _ChapterRow({
    required this.chapterKey,
    required this.index,
    required this.expanded,
    required this.onToggle,
  });

  final String chapterKey;
  final int index;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contents = ref.watch(chapterContentsProvider(chapterKey)).value;
    final lines = ref.watch(chapterLinesProvider(chapterKey)).value;
    final classes = ref.watch(chapterClassesProvider(chapterKey));
    // In a book without any classes it would say nothing. The cards above
    // the contents read this anyway.
    final bookHasClasses = ref.watch(
      lectureChaptersProvider.select((c) => c.value?.isNotEmpty ?? false),
    );
    return ChapterContentsTile(
      name: ref.watch(chapterNameProvider)(chapterKey, index),
      mark: ref.watch(chapterMarkProvider)(chapterKey, index),
      summary: contents == null || lines == null
          ? null
          : _summary(contents, lines),
      entries: contents?.entries ?? const [],
      classes: classes.value,
      noClasses:
          bookHasClasses &&
          classes.hasValue &&
          !classes.hasError &&
          classes.value == null,
      expanded: expanded,
      onToggle: onToggle,
      onOpen: () => context.go(TextRoutes.chapter(chapterKey)),
      onOpenSection: (e) =>
          context.go(TextRoutes.chapter(chapterKey, lineId: e.lineId)),
    );
  }

  /// The layout's summary, else the chapter's opening words.
  static String? _summary(ChapterContents contents, Map<String, String> lines) {
    if (contents.summary case final summary?) return summary;
    final first = lines.values.firstOrNull;
    return first == null ? null : readableSnippet(first, maxChars: 80);
  }
}
