import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/playback_providers.dart';

/// Pushes into a child node using flat routes.
void navigateToChild(BuildContext context, NavigationChild child) {
  switch (child) {
    case SubTagChild(:final tag):
      context.push('/nav/${tag.id}');
    case LectureChild(:final lecture):
      context.push('/lecture/${lecture.id}');
    case SeriesChild(:final series):
      context.push('/series/${series.id}');
    case MetaTagChild(:final tag):
      context.push('/meta/${tag.id}');
  }
}

/// Navigates to a breadcrumb entry, replacing the current stack (context.go).
void goBreadcrumb(BuildContext context, NavigationChild child) {
  switch (child) {
    case SubTagChild(:final tag):
      context.go('/nav/${tag.id}');
    case LectureChild(:final lecture):
      context.go('/lecture/${lecture.id}');
    case SeriesChild(:final series):
      context.go('/series/${series.id}');
    case MetaTagChild(:final tag):
      context.go('/meta/${tag.id}');
  }
}

/// Navigates to a [UserTarget] using the canonical flat route for each variant.
void navigateToTarget(BuildContext context, UserTarget target) {
  switch (target) {
    case LectureUserTarget(:final id):
      context.push('/lecture/$id');
    case SeriesUserTarget(:final id):
      context.push('/series/$id');
    case NavigationTagUserTarget(:final id):
      context.push('/nav/$id');
    case MetaTagUserTarget(:final id):
      context.push('/meta/$id');
  }
}

/// Start (or resume) playback of [lecture].
void playLecture(
  WidgetRef ref,
  Lecture lecture, {
  String? seriesId,
}) {
  if (lecture.representations.isEmpty) return;
  ref.read(playbackProvider.notifier).load(
        lecture,
        lecture.representations.first,
        seriesId: seriesId,
      );
}

/// Navigate to [lecture]'s page and kick off playback in the same gesture,
/// so audio is already loading by the time the page renders.
void openAndPlayLecture(
  BuildContext context,
  WidgetRef ref,
  Lecture lecture, {
  String? seriesId,
}) {
  context.push('/lecture/${lecture.id}');
  playLecture(ref, lecture, seriesId: seriesId);
}
