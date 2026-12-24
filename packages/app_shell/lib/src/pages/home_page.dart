import 'package:data_models/data_models.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:app_core/app_core.dart';

import '../library_config.dart';
import '../router/library_paths.dart';
import '../router/navigation_utils.dart';
import '../widgets/main_scaffold.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeDataProvider);
    final recentsAsync = ref.watch(recentsProvider);
    // Open "More" when the class being played is under one of its items.
    final playingExtra = ref.watch(playingInsideExtraOfProvider(null)).value;
    final config = ref.watch(libraryConfigProvider);
    final area = ref.watch(currentAreaProvider);

    return PageScaffold(
      pageId: PageId.home,
      body: homeAsync.when(
        loading: () => const ContentLoadingIndicator(),
        error: (e, _) => ContentErrorWidget(error: e),
        data: (homeData) {
          final header = config.homeHeader?.call(context);
          void selectArea(ContentArea a) =>
              ref.read(appSettingsProvider.notifier).setArea(a.id);
          if (homeData.areas.isNotEmpty && area == null) {
            return AreaChooser(
              areas: homeData.areas,
              onSelected: selectArea,
              header: header,
            );
          }
          final recents = recentsAsync.value ?? [];
          final cappedRecents = recents.take(5).toList();
          return HomeScreen(
            // A new area is a new list: from the top, "More" as it opens.
            key: ValueKey(area?.id),
            homeData: area == null
                ? homeData
                : homeData.copyWith(topLevelItems: area.topLevelItems),
            header: area == null || homeData.areas.length < 2
                ? header
                : _HomeHeader(
                    header: header,
                    switcher: AreaSwitcher(
                      areas: homeData.areas,
                      current: area,
                      onSelected: selectArea,
                    ),
                  ),
            recentItems: cappedRecents,
            // With areas, only when that item is in the one shown.
            moreInitiallyExpanded:
                playingExtra != null &&
                (area == null ||
                    area.topLevelItems.any(
                      (i) => _keyOf(i.target) == playingExtra,
                    )),
            onTopLevelItemTapped: (item) {
              context.push(switch (item.target) {
                NavigationTagTarget(:final tagId) => LibraryPaths.navigationTag(
                  tagId,
                ),
                MetaTagTarget(:final tagId) => LibraryPaths.metaTag(tagId),
              });
            },
            onRecentItemTapped: (item) =>
                navigateToTarget(context, item.target),
            onViewAllRecents: () => context.push(LibraryPaths.recents),
          );
        },
      ),
    );
  }
}

String _keyOf(TopLevelTarget target) => switch (target) {
  NavigationTagTarget(:final tagId) => UserTarget.navigationTag(tagId).key,
  MetaTagTarget(:final tagId) => UserTarget.metaTag(tagId).key,
};

/// The app's own [header], then the area being browsed.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.header, required this.switcher});

  final Widget? header;
  final Widget switcher;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (header != null) ...[header!, const SizedBox(height: 16)],
      switcher,
    ],
  );
}
