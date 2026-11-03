import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';
import 'package:ui/ui.dart';

import '../providers/text_providers.dart';

/// A chapter's text. (Skeleton: the lines, right to left.)
class ChapterReaderPage extends ConsumerWidget {
  const ChapterReaderPage({super.key, required this.chapterKey, this.lineId});

  final String chapterKey;
  final String? lineId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapter = ref.watch(chapterProvider(chapterKey));
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: chapter.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (chapter) => Directionality(
          textDirection: TextDirection.rtl,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final l in chapter.allLines) Text(l.text)],
          ),
        ),
      ),
    );
  }
}
