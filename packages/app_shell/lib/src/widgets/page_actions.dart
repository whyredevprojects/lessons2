import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../library_config.dart';

/// The app's `ItemsAction`s for the items picked on [page]. The ids picked
/// are their targets' keys; [order] is every item's, as the page lists them.
List<PickAction> pickActions(
  BuildContext context,
  WidgetRef ref, {
  required UserTarget page,
  required List<UserTarget> order,
}) => [
  for (final action in ref.watch(libraryConfigProvider).itemsActions)
    PickAction(
      label: action.label(context.l10n),
      icon: action.icon,
      onPicked: (ids) => action.run(context, ref, [
        for (final t in order)
          if (ids.contains(t.key)) t,
      ], page: page),
    ),
];

/// What can be done with [page] (a section or a series): the app's
/// `ItemsAction`s, picking some of its items, and, for a page without a
/// heart of its own, making it a favorite.
class PageActions extends ConsumerWidget {
  const PageActions({
    super.key,
    required this.page,
    required this.picks,
    this.favorite = false,
  });

  final UserTarget page;
  final Picks? picks;
  final bool favorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final actions = ref.watch(libraryConfigProvider).itemsActions;
    final picks = this.picks;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final action in actions)
                  if (action.isOn(ref, page) case final on)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          action.run(context, ref, [page], page: page),
                      icon: Icon(on ? Icons.check : action.icon, size: 18),
                      label: Text(action.label(words, ofPage: true, on: on)),
                    ),
                if (picks != null)
                  TextButton.icon(
                    key: TestKeys.startPicking,
                    onPressed: picks.active ? null : picks.start,
                    icon: const Icon(Icons.checklist, size: 18),
                    label: Text(words.select),
                  ),
              ],
            ),
          ),
          if (favorite) FavoriteSection(page),
        ],
      ),
    );
  }
}

/// The heart of a section's page.
class FavoriteSection extends ConsumerWidget {
  const FavoriteSection(this.target, {super.key});

  final UserTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(isFavoritedProvider(target)).value;
    final title = ref.watch(breadcrumbsProvider(target)).value?.lastOrNull;
    return IconButton(
      key: TestKeys.favoriteToggle,
      tooltip: on ?? false
          ? context.l10n.removeFromFavorites
          : context.l10n.addToFavorites,
      onPressed: on == null || title == null
          ? null
          : () {
              final favorites = ref.read(favoritesProvider.notifier);
              on
                  ? favorites.remove(target)
                  : favorites.add(target, title.target.title);
            },
      icon: Icon(
        on ?? false ? Icons.favorite : Icons.favorite_outline,
        color: on ?? false ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }
}

/// What can be done with one class, under its player: [first], then the app's
/// `ItemsAction`s.
class ClassActions extends ConsumerWidget {
  const ClassActions(this.lecture, {super.key, required this.first});

  final Lecture lecture;

  /// The page's own actions, before the app's.
  final List<Widget> first;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(libraryConfigProvider).itemsActions;
    final target = UserTarget.lecture(lecture.id);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          ...first,
          for (final action in actions)
            if (action.isOn(ref, target) case final on)
              TextButton.icon(
                onPressed: () =>
                    action.run(context, ref, [target], page: target),
                icon: Icon(on ? Icons.check : action.icon, size: 18),
                label: Text(action.label(context.l10n, on: on)),
              ),
        ],
      ),
    );
  }
}
