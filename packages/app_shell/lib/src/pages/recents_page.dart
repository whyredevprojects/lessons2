import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class RecentsPage extends ConsumerWidget {
  const RecentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsAsync = ref.watch(recentsProvider);

    return PageScaffold(
      pageId: PageId.recents,
      body: recentsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (recents) => RecentsScreen(
              recents: recents,
              onItemTapped: (item) => navigateToTarget(context, item.target),
            ),
      ),
    );
  }
}
