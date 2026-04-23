import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Parses a URL breadcrumb segment into a [UserTarget].
/// Bare segments (no colon) default to [NavigationTagUserTarget].
/// Rejects `lecture:` / `series:` prefixes — not valid in breadcrumb position.
UserTarget parseBreadcrumbSegment(String segment) {
  if (!segment.contains(':')) {
    return UserTarget.navigationTag(segment);
  }
  final parsed = UserTarget.parseKey(segment);
  switch (parsed) {
    case NavigationTagUserTarget():
    case MetaTagUserTarget():
      return parsed;
    default:
      throw FormatException(
        'Breadcrumb segments must be nav: or meta: — got "$segment"',
      );
  }
}

/// Serialises a [UserTarget] to a URL breadcrumb segment.
/// NavigationTag uses bare form; MetaTag uses `meta:id`.
/// Lecture/series exclusion is intentional — breadcrumb position only holds tag-like targets.
String breadcrumbSegmentFor(UserTarget target) {
  if (target is NavigationTagUserTarget) return target.id;
  if (target is MetaTagUserTarget) return 'meta:${target.id}';
  throw ArgumentError(
    'Only nav and meta targets have breadcrumb segments — got ${target.key}',
  );
}

/// Navigates to a [UserTarget] using the canonical route for each variant.
void navigateToTarget(BuildContext context, UserTarget target) {
  switch (target) {
    case LectureUserTarget(:final id):
      context.go('/lecture/$id');
    case SeriesUserTarget(:final id):
      context.go('/series/$id');
    case NavigationTagUserTarget(:final id):
      context.go('/nav/$id');
    case MetaTagUserTarget(:final id):
      context.go('/nav/meta:$id');
  }
}
