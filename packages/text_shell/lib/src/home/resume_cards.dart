import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../router/text_routes.dart';
import '../text/chapter_lines.dart';
import 'home_providers.dart';
import 'home_widgets.dart';

/// The top of the text's home: "continue where you left off", and the class
/// being listened to; nothing when neither applies. [keys] are the chapters
/// of `chapterKeysProvider`.
class TextResumeCards extends ConsumerWidget {
  const TextResumeCards({super.key, required this.keys});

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
