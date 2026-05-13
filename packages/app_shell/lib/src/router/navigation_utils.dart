import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/playback_providers.dart';

/// Navigates to [child]. Uses [context.go] by default to ensure URL updates.
void navigateTo(
  BuildContext context,
  NavigationChild child, {
  bool replace = false,
}) {
  final String path;
  switch (child) {
    case SubTagChild(:final tag):
      path = '/nav/${tag.id}';
    case LectureChild(:final lecture):
      path = '/lecture/${lecture.id}';
    case SeriesChild(:final series):
      path = '/series/${series.id}';
    case MetaTagChild(:final tag):
      path = '/meta/${tag.id}';
  }
  // We use .go() for everything now to ensure the URL bar updates correctly
  // especially on Web. GoRouter will still maintain a proper back stack
  // because these routes are nested under '/'.
  context.go(path);
}

/// Parses the current [state] to derive a [UserTarget] if the path matches
/// one of the canonical detail routes.
UserTarget? deriveTarget(GoRouterState state) {
  final path = state.uri.path;
  if (path.startsWith('/lecture/')) {
    return UserTarget.lecture(state.pathParameters['lectureId']!);
  }
  if (path.startsWith('/series/')) {
    return UserTarget.series(state.pathParameters['seriesId']!);
  }
  if (path.startsWith('/nav/')) {
    return UserTarget.navigationTag(state.pathParameters['tagId']!);
  }
  if (path.startsWith('/meta/')) {
    return UserTarget.metaTag(state.pathParameters['metaId']!);
  }
  return null;
}

/// Navigates to a [UserTarget] using the canonical flat route for each variant.
void navigateToTarget(BuildContext context, UserTarget target) {
  final String path = switch (target) {
    LectureUserTarget(:final id) => '/lecture/$id',
    SeriesUserTarget(:final id) => '/series/$id',
    NavigationTagUserTarget(:final id) => '/nav/$id',
    MetaTagUserTarget(:final id) => '/meta/$id',
  };
  context.go(path);
}

/// Start (or resume) playback of [lecture].
void playLecture(WidgetRef ref, Lecture lecture, {String? seriesId}) {
  if (lecture.representations.isEmpty) return;
  ref
      .read(playbackProvider.notifier)
      .load(lecture, lecture.representations.first, seriesId: seriesId);
}

/// Navigate to [lecture]'s page and kick off playback in the same gesture,
/// so audio is already loading by the time the page renders.
void openAndPlayLecture(
  BuildContext context,
  WidgetRef ref,
  Lecture lecture, {
  String? seriesId,
}) {
  context.go('/lecture/${lecture.id}');
  playLecture(ref, lecture, seriesId: seriesId);
}
