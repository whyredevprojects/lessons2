import 'package:data_models/data_models.dart';

/// One step of an item's ancestry: the item itself or one of its parents.
typedef ExtraChainLink = ({
  UserTarget target,
  bool extra,
  List<String> metaTagIds,
});

/// The ancestry of [target], from the item itself up to its root, walking
/// `parentId` the way `breadcrumbsProvider` does (a lecture's parent may be
/// a series or a navigation tag; [seriesId], when given, is the series a
/// lecture is played in and wins over its `parentId`).
///
/// A parent that cannot be found ends the chain; a cycle ends it too.
Future<List<ExtraChainLink>> extraChainOf(
  ContentDataSource ds,
  UserTarget target, {
  String? seriesId,
}) async {
  final chain = <ExtraChainLink>[];
  final visited = <String>{};

  Future<void> addTag(String? tagId) async {
    while (tagId != null && visited.add(UserTarget.navigationTag(tagId).key)) {
      final NavigationTag tag;
      try {
        tag = await ds.getNavigationTag(tagId);
      } on ContentNotFoundException {
        return;
      }
      chain.add((
        target: UserTarget.navigationTag(tag.id),
        extra: tag.extra,
        metaTagIds: const [],
      ));
      tagId = tag.parentId;
    }
  }

  Future<void> addSeries(Series series) async {
    if (!visited.add(UserTarget.series(series.id).key)) return;
    chain.add((
      target: UserTarget.series(series.id),
      extra: series.extra,
      metaTagIds: series.metaTagIds,
    ));
    await addTag(series.parentId);
  }

  switch (target) {
    case NavigationTagUserTarget(:final id):
      await addTag(id);
    case SeriesUserTarget(:final id):
      try {
        await addSeries(await ds.getSeries(id));
      } on ContentNotFoundException {
        // Nothing to walk.
      }
    case MetaTagUserTarget(:final id):
      chain.add((
        target: UserTarget.metaTag(id),
        extra: false,
        metaTagIds: const [],
      ));
    case LectureUserTarget(:final id):
      final Lecture lecture;
      try {
        lecture = await ds.getLecture(id);
      } on ContentNotFoundException {
        return chain;
      }
      return extraChainOfLecture(ds, lecture, seriesId: seriesId);
  }
  return chain;
}

/// [extraChainOf] for a [Lecture] already in hand.
Future<List<ExtraChainLink>> extraChainOfLecture(
  ContentDataSource ds,
  Lecture lecture, {
  String? seriesId,
}) async {
  final self = (
    target: UserTarget.lecture(lecture.id),
    extra: lecture.extra,
    metaTagIds: lecture.metaTagIds,
  );
  Series? series;
  final candidate = seriesId ?? lecture.parentId;
  if (candidate != null) {
    // A series is the parent iff it resolves and lists this lecture (the
    // same disambiguation as breadcrumbs).
    try {
      final s = await ds.getSeries(candidate);
      if (s.lectureRefs.contains(lecture.id)) series = s;
    } catch (_) {
      // Not a series id.
    }
  }
  if (series != null) {
    final rest = await extraChainOf(ds, UserTarget.series(series.id));
    return [self, ...rest];
  }
  final parentTag = lecture.parentId;
  if (parentTag == null) return [self];
  final rest = await extraChainOf(ds, UserTarget.navigationTag(parentTag));
  return [self, ...rest];
}

/// Whether [target] is effectively extra (also `isEffectivelyExtraProvider`): it or an ancestor in its
/// `parentId` chain is marked `extra`.
Future<bool> isTargetEffectivelyExtra(
  ContentDataSource ds,
  UserTarget target, {
  String? seriesId,
}) async =>
    (await extraChainOf(ds, target, seriesId: seriesId)).any((l) => l.extra);

/// The extra root of [target]: the nearest item in its chain (itself
/// included) that is marked `extra`, or null when [target] is not
/// effectively extra.
Future<UserTarget?> extraRootOf(
  ContentDataSource ds,
  UserTarget target, {
  String? seriesId,
}) async {
  for (final link in await extraChainOf(ds, target, seriesId: seriesId)) {
    if (link.extra) return link.target;
  }
  return null;
}

/// The key ([UserTarget.key]) of the extra child of [list] that contains
/// [lecture] (the lecture itself, or the extra item it sits under), or null
/// when [lecture] is not inside one of [list]'s extra children.
///
/// [list] null means the home list: the answer is then the root of
/// [lecture]'s chain when that root, or the home item for it, is extra.
/// For a meta tag, whose children cut across the tree, it is the child
/// (the lecture or its series, carrying the meta tag) that is effectively
/// extra.
Future<String?> extraChildContaining(
  ContentDataSource ds,
  UserTarget? list,
  Lecture lecture, {
  String? seriesId,
}) async {
  final chain = await extraChainOfLecture(ds, lecture, seriesId: seriesId);
  switch (list) {
    case null:
      final root = chain.last;
      if (root.extra) return root.target.key;
      final home = await ds.getHomeData();
      for (final item in home.allTopLevelItems) {
        if (!item.extra) continue;
        switch (item.target) {
          case NavigationTagTarget(:final tagId)
              when UserTarget.navigationTag(tagId).key == root.target.key:
            return root.target.key;
          case MetaTagTarget(:final tagId)
              when chain.any((l) => l.metaTagIds.contains(tagId)):
            return UserTarget.metaTag(tagId).key;
          default:
            break;
        }
      }
      return null;
    case MetaTagUserTarget(:final id):
      for (var i = 0; i < chain.length; i++) {
        if (!chain[i].metaTagIds.contains(id)) continue;
        if (chain.skip(i).any((l) => l.extra)) return chain[i].target.key;
      }
      return null;
    case LectureUserTarget():
      return null;
    case NavigationTagUserTarget() || SeriesUserTarget():
      final i = chain.indexWhere((l) => l.target.key == list.key);
      if (i <= 0) return null;
      final child = chain[i - 1];
      return child.extra ? child.target.key : null;
  }
}
