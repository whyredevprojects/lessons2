import 'package:freezed_annotation/freezed_annotation.dart';

import 'navigation_child.dart';

part 'navigation_crumb.freezed.dart';

@freezed
class NavigationCrumb with _$NavigationCrumb {
  const factory NavigationCrumb({
    required String title,
    required NavigationChild target,
  }) = _NavigationCrumb;
}
