import 'package:freezed_annotation/freezed_annotation.dart';

import 'navigation_child.dart';

part 'navigation_crumb.freezed.dart';
part 'navigation_crumb.g.dart';

@Freezed()
abstract class NavigationCrumb with _$NavigationCrumb {
  const factory NavigationCrumb({
    required String title,
    required NavigationChild target,
  }) = _NavigationCrumb;

  factory NavigationCrumb.fromJson(Map<String, dynamic> json) =>
      _$NavigationCrumbFromJson(json);
}
