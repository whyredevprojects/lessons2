import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell.dart';

import 'contents_list.dart';
import 'library_providers.dart';

/// Where the reader left off, then the books.
class LibraryHomePage extends ConsumerWidget {
  const LibraryHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(textLibraryProvider);
    return ContentsList(
      name: context.l10n.library,
      header: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: TextResumeCards(keys: library.chapterKeys),
      ),
      nodes: library.books,
    );
  }
}
