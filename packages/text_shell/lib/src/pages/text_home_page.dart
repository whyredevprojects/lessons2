import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/text_providers.dart';
import '../router/text_routes.dart';

/// The book's home: its contents. (Skeleton: a plain chapter list.)
class TextHomePage extends ConsumerWidget {
  const TextHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(chapterKeysProvider);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: keys.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (keys) => ListView(
          children: [
            for (final (i, key) in keys.indexed)
              ListTile(
                title: Text('Chapter ${i + 1}'),
                onTap: () => context.go(TextRoutes.chapter(key)),
              ),
          ],
        ),
      ),
    );
  }
}
