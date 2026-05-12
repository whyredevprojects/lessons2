import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/favorites_providers.dart';
import '../providers/recents_providers.dart';

/// Builds the remediation buttons shown on a lecture/series load error when
/// the underlying content no longer exists. Returns an empty list for any
/// other error (transient network, parse failure, …) — those are recoverable
/// via the retry button alone.
List<Widget> missingContentActions({
  required BuildContext context,
  required WidgetRef ref,
  required Object error,
  required UserTarget target,
  required bool isFavorited,
  required bool isRecent,
}) {
  if (error is! ContentNotFoundException) return const [];
  return [
    if (isFavorited)
      OutlinedButton.icon(
        onPressed: () {
          ref.read(favoritesProvider.notifier).remove(target);
          context.go('/');
        },
        icon: const Icon(Icons.favorite_border),
        label: const Text('Remove from favorites'),
      ),
    if (isRecent)
      OutlinedButton.icon(
        onPressed: () {
          ref.read(recentsProvider.notifier).remove(target);
          context.go('/');
        },
        icon: const Icon(Icons.history),
        label: const Text('Remove from recents'),
      ),
  ];
}
