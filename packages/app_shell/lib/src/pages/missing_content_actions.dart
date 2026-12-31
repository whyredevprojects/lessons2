import 'package:data_models/data_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';

import '../router/library_paths.dart';
import '../widgets/share_class.dart';

/// Builds the remediation buttons shown on a lecture/series load error when
/// the underlying content no longer exists. Returns an empty list for any
/// other error (transient network, parse failure, …) — those are recoverable
/// via the retry button alone. [page] is where the website has it.
List<Widget> missingContentActions({
  required BuildContext context,
  required WidgetRef ref,
  required Object error,
  required UserTarget target,
  required bool isFavorited,
  required bool isRecent,
  Uri? page,
}) {
  if (error is! ContentNotFoundException) return const [];
  return [
    if (page != null) OpenOnWebsiteButton(page),
    if (isFavorited)
      OutlinedButton.icon(
        onPressed: () {
          ref.read(favoritesProvider.notifier).remove(target);
          _leave(context);
        },
        icon: const Icon(Icons.favorite_border),
        label: Text(context.l10n.removeFromFavorites),
      ),
    if (isRecent)
      OutlinedButton.icon(
        onPressed: () {
          ref.read(recentsProvider.notifier).remove(target);
          _leave(context);
        },
        icon: const Icon(Icons.history),
        label: Text(context.l10n.removeFromRecents),
      ),
  ];
}

/// Leaves the missing page: back to where it was opened from, else to the
/// library's home.
void _leave(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(LibraryPaths.home);
  }
}
