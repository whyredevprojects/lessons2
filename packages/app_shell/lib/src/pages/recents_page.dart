import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';

import '../providers/auth_providers.dart';
import '../providers/cloud_banner_provider.dart';
import '../providers/recents_providers.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class RecentsPage extends ConsumerWidget {
  const RecentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentsAsync = ref.watch(recentsProvider);
    final user = ref.watch(currentUserProvider);
    final bannerDismissedAsync = ref.watch(cloudBannerDismissedProvider);
    final bannerDismissed = bannerDismissedAsync.value ?? false;
    final showBanner = user == null && !bannerDismissed;

    return PageScaffold(
      pageId: PageId.recents,
      body: recentsAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data:
            (recents) => RecentsScreen(
              recents: recents,
              showCloudBackupBanner: showBanner,
              onBannerDismissed: () => dismissCloudBanner(),
              onBannerLoginTapped: () => context.push('/login'),
              onItemTapped:
                  (item) => navigateToTargetWithBreadcrumbs(
                    context,
                    item.target,
                    BreadcrumbRef.toTargets(item.breadcrumbs),
                  ),
            ),
      ),
    );
  }
}
