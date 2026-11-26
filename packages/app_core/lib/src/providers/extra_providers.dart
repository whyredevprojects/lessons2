import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../content/extra_content.dart';
import 'infrastructure_providers.dart';
import 'playback_providers.dart';

part 'extra_providers.g.dart';

/// Whether [target] is effectively extra: it or an ancestor in its
/// `parentId` chain is marked `extra` (see `isTargetEffectivelyExtra`).
@riverpod
Future<bool> isEffectivelyExtra(Ref ref, UserTarget target) =>
    isTargetEffectivelyExtra(ref.watch(contentDataSourceProvider), target);

/// The key ([UserTarget.key]) of the extra child of [list] that holds the
/// loaded class, or null (see `extraChildContaining`). [list] null is the
/// home list. A page uses it to open its "More" group when the class being
/// played lives there.
@riverpod
Future<String?> playingInsideExtraOf(Ref ref, UserTarget? list) async {
  final (lecture, seriesId) = ref.watch(
    playbackProvider.select((s) => (s.currentLecture, s.seriesId)),
  );
  if (lecture == null) return null;
  return extraChildContaining(
    ref.watch(contentDataSourceProvider),
    list,
    lecture,
    seriesId: seriesId,
  );
}
