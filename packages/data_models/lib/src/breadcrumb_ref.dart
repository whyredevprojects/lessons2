import 'package:freezed_annotation/freezed_annotation.dart';

import 'user_target.dart';

part 'breadcrumb_ref.freezed.dart';

/// Kind of entity referenced by a [BreadcrumbRef].
///
/// Deliberately omits lecture — lectures are leaves, never breadcrumbs.
enum BreadcrumbRefType { navigationTag, metaTag, series }

/// A single step in a saved breadcrumb trail.
///
/// Flat, non-sealed Freezed class so favorites and recents can persist a trail
/// without coupling their on-disk shape to the [UserTarget] sealed union.
/// Convert via [BreadcrumbRef.fromTarget] / [BreadcrumbRef.toTarget] at the
/// boundaries.
@freezed
abstract class BreadcrumbRef with _$BreadcrumbRef {
  const factory BreadcrumbRef({
    required BreadcrumbRefType type,
    required String id,
  }) = _BreadcrumbRef;

  const BreadcrumbRef._();

  factory BreadcrumbRef.fromTarget(UserTarget target) => switch (target) {
        NavigationTagUserTarget(:final id) =>
          BreadcrumbRef(type: BreadcrumbRefType.navigationTag, id: id),
        MetaTagUserTarget(:final id) =>
          BreadcrumbRef(type: BreadcrumbRefType.metaTag, id: id),
        SeriesUserTarget(:final id) =>
          BreadcrumbRef(type: BreadcrumbRefType.series, id: id),
        LectureUserTarget() => throw ArgumentError(
            'Lectures are leaves, not breadcrumbs — got ${target.key}',
          ),
      };

  static List<BreadcrumbRef> fromTargets(List<UserTarget> targets) =>
      targets.map(BreadcrumbRef.fromTarget).toList(growable: false);

  static List<UserTarget> toTargets(List<BreadcrumbRef> refs) =>
      refs.map((r) => r.toTarget()).toList(growable: false);

  UserTarget toTarget() => switch (type) {
        BreadcrumbRefType.navigationTag => UserTarget.navigationTag(id),
        BreadcrumbRefType.metaTag => UserTarget.metaTag(id),
        BreadcrumbRefType.series => UserTarget.series(id),
      };
}
