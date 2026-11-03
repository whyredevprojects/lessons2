import 'package:data_models/data_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'infrastructure_providers.dart';

part 'playback_position_providers.g.dart';

@riverpod
Stream<PlaybackPositionItem?> playbackPosition(Ref ref, String lectureId) =>
    ref.watch(userStateDataSourceProvider).watchPlaybackPosition(lectureId);
