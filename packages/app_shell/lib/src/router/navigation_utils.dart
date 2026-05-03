import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/playback_providers.dart';

/// Navigates to [child]. Pushes by default; pass [replace] true to go (replace stack).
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
  if (replace) {
    context.go(path);
  } else {
    context.push(path);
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
