import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../home/home_providers.dart';
import '../home/home_widgets.dart';
import '../plugin/text_extension.dart';
import '../providers/text_playback.dart';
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
            ? const Center(child: Text('This book has no chapters yet'))
            : _contents(context, keys),
      ),
    );
  }

  Widget _contents(BuildContext context, List<String> keys) {
    final theme = Theme.of(context);
    final header = <Widget>[
      _ResumeCards(keys: keys),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(
          'Contents',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    ];
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 12, bottom: 24),
          itemCount: header.length + keys.length,
          itemBuilder: (context, i) {
            if (i < header.length) return header[i];
            final index = i - header.length;
            final key = keys[index];
            return _ChapterRow(
              key: ValueKey(key),
              chapterKey: key,
              index: index,
              expanded: _expanded.contains(key),
              onToggle: () => setState(() {
                if (!_expanded.remove(key)) _expanded.add(key);
              }),
            );
          },
        ),
      ),
    );
  }
}

/// The continue and listening cards; nothing when neither applies.
class _ResumeCards extends ConsumerWidget {
  const _ResumeCards({required this.keys});

  final List<String> keys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastRead = ref.watch(textSettingsProvider.select((s) => s.lastRead));
    final lecture = ref.watch(playbackProvider.select((s) => s.currentLecture));
    final isPlaying = ref.watch(playbackProvider.select((s) => s.isPlaying));
    final followed = ref.watch(playingChapterProvider);
    final name = ref.watch(chapterNameProvider);

    final readIndex = lastRead == null ? -1 : keys.indexOf(lastRead.chapterKey);
    final followedIndex = followed == null ? -1 : keys.indexOf(followed);

    final cards = <Widget>[
      if (lastRead != null && readIndex >= 0)
        _ContinueCard(
          chapterKey: lastRead.chapterKey,
          lineId: lastRead.lineId,
          name: name(lastRead.chapterKey, readIndex),
        ),
      if (lecture != null && followed != null && followedIndex >= 0)
        ListeningCard(
          lectureTitle: lecture.title,
          chapterName: name(followed, followedIndex),
          isPlaying: isPlaying,
          onTap: () async {
            final place = await ref.read(textPlaybackProvider).placeOfPlaying();
            if (!context.mounted) return;
            context.go(
              TextRoutes.chapter(
                place?.chapterKey ?? followed,
                lineId: place?.lineId,
              ),
            );
          },
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: cards,
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({
    required this.chapterKey,
    required this.lineId,
    required this.name,
  });

  final String chapterKey;
  final String? lineId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contents = ref.watch(chapterContentsProvider(chapterKey)).value;
    final lines = ref.watch(chapterLinesProvider(chapterKey)).value;
    final lineId = this.lineId;
    final text = lineId == null ? null : lines?[lineId];
    // A line id the chapter no longer has (an edit removed it) opens the
    // chapter at its start rather than at a missing anchor.
    final known = lines == null || text != null;
    return ContinueReadingCard(
      chapterName: name,
      section: lineId == null ? null : contents?.entryAt(lineId),
      snippet: text == null ? null : readableSnippet(text, maxChars: 160),
      onTap: () => context.go(
        TextRoutes.chapter(chapterKey, lineId: known ? lineId : null),
      ),
    );
  }
}

class _ChapterRow extends ConsumerWidget {
  const _ChapterRow({
    super.key,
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
    final classes = ref.watch(chapterClassesProvider(chapterKey)).value;
    return ChapterContentsTile(
      name: ref.watch(chapterNameProvider)(chapterKey, index),
      mark: ref.watch(chapterMarkProvider)(chapterKey, index),
      summary: contents == null || lines == null
          ? null
          : _summary(contents, lines),
      entries: contents?.entries ?? const [],
      classes: classes,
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
