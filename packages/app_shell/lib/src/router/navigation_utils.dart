import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:result_dart/result_dart.dart';

import '../providers/playback_providers.dart';

/// Parses a URL breadcrumb segment into a [UserTarget].
/// Bare segments (no colon) default to [NavigationTagUserTarget].
/// Returns [Failure] for `lecture:` prefix — not valid in breadcrumb position.
ResultDart<UserTarget, FormatException> parseBreadcrumbSegment(String segment) {
  try {
    if (!segment.contains(':')) {
      return Success(UserTarget.navigationTag(segment));
    }
    final parsed = UserTarget.parseKey(segment);
    if (parsed is NavigationTagUserTarget ||
        parsed is MetaTagUserTarget ||
        parsed is SeriesUserTarget) {
      return Success(parsed);
    }
    return Failure(
      FormatException(
        'Breadcrumb segments must be nav, meta, or series — got "$segment"',
      ),
    );
  } on FormatException catch (e) {
    return Failure(e);
  }
}

/// Serialises a [UserTarget] to a URL breadcrumb segment.
/// NavigationTag uses bare form; MetaTag uses `meta:id`; Series uses `series:id`.
String breadcrumbSegmentFor(UserTarget target) {
  if (target is NavigationTagUserTarget) return target.id;
  if (target is MetaTagUserTarget) return 'meta:${target.id}';
  if (target is SeriesUserTarget) return 'series:${target.id}';
  throw ArgumentError(
    'Only nav, meta, and series targets have breadcrumb segments — got ${target.key}',
  );
}

/// Navigate to breadcrumb [index] within [targets]. [targets] is the full
/// chain including the current page's own target.
void navigateToBreadcrumb(
  BuildContext context,
  List<UserTarget> targets,
  int index,
) {
  final targetSeg = breadcrumbSegmentFor(targets[index]);
  final parentSegs =
      targets.sublist(0, index).map(breadcrumbSegmentFor).toList();
  if (parentSegs.isEmpty) {
    context.go('/nav/$targetSeg');
  } else {
    context.go('/nav/${parentSegs.join("/")}/$targetSeg');
  }
}

/// Navigate from a parent chain [parents] into a [child] node.
void navigateToChild(
  BuildContext context,
  List<UserTarget> parents,
  NavigationChild child,
) {
  final parentPath = parents.map(breadcrumbSegmentFor).join('/');
  switch (child) {
    case SubTagChild(:final tag):
      context.push('/nav/$parentPath/tag/${tag.id}');
    case LectureChild(:final lecture):
      context.push('/nav/$parentPath/lecture/${lecture.id}');
    case SeriesChild(:final series):
      context.push('/nav/$parentPath/series:${series.id}');
    case MetaTagChild(:final tag):
      context.push('/nav/$parentPath/meta/${tag.id}');
  }
}

/// Navigates to a [UserTarget] using the canonical route for each variant.
void navigateToTarget(BuildContext context, UserTarget target) {
  switch (target) {
    case LectureUserTarget(:final id):
      context.push('/lecture/$id');
    case SeriesUserTarget(:final id):
      context.push('/series/$id');
    case NavigationTagUserTarget(:final id):
      context.push('/nav/$id');
    case MetaTagUserTarget(:final id):
      context.push('/nav/meta:$id');
  }
}

/// Navigates to [target] preserving the trail in [breadcrumbs] so the
/// destination page renders with its full breadcrumb bar. When
/// [breadcrumbs] is empty, delegates to [navigateToTarget].
void navigateToTargetWithBreadcrumbs(
  BuildContext context,
  UserTarget target,
  List<UserTarget> breadcrumbs,
) {
  if (breadcrumbs.isEmpty) {
    navigateToTarget(context, target);
    return;
  }
  final crumbPath = breadcrumbs.map(breadcrumbSegmentFor).join('/');
  switch (target) {
    case LectureUserTarget(:final id):
      context.push('/nav/$crumbPath/lecture/$id');
    case NavigationTagUserTarget(:final id):
      context.push('/nav/$crumbPath/tag/$id');
    case MetaTagUserTarget(:final id):
      context.push('/nav/$crumbPath/meta/$id');
    case SeriesUserTarget(:final id):
      context.push('/nav/$crumbPath/series:$id');
  }
}

/// Start (or resume) playback of [lecture]. Mirrors the first-play branch in
/// `LecturePage.onPlayPause`: calls `PlaybackNotifier.load`, which honours
/// saved positions and downloads.
void playLecture(
  WidgetRef ref,
  Lecture lecture,
  List<UserTarget> breadcrumbTargets,
) {
  if (lecture.representations.isEmpty) return;
  ref.read(playbackProvider.notifier).load(
        lecture,
        lecture.representations.first,
        breadcrumbTargets: breadcrumbTargets,
      );
}

/// Navigate to [lecture]'s page (preserving [breadcrumbTargets]) and kick off
/// playback in the same gesture, so audio is already loading by the time the
/// page renders.
void openAndPlayLecture(
  BuildContext context,
  WidgetRef ref,
  Lecture lecture,
  List<UserTarget> breadcrumbTargets,
) {
  navigateToTargetWithBreadcrumbs(
    context,
    UserTarget.lecture(lecture.id),
    breadcrumbTargets,
  );
  playLecture(ref, lecture, breadcrumbTargets);
}
