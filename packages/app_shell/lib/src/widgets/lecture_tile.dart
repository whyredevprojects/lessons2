import 'package:data_models/data_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ui/ui.dart';

import '../providers/playback_position_providers.dart';
import '../providers/progress_providers.dart';

class LectureTile extends ConsumerWidget {
  final Lecture lecture;
  final VoidCallback? onTap;
  final VoidCallback? onPlayTapped;

  const LectureTile({
    super.key,
    required this.lecture,
    this.onTap,
    this.onPlayTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCompleted = ref.watch(
      completedLectureIdsProvider.select(
        (async) => async.value?.contains(lecture.id) ?? false,
      ),
    );
    final positionAsync = ref.watch(playbackPositionProvider(lecture.id));

    return LectureTileView(
      lecture: lecture,
      isCompleted: isCompleted,
      position: positionAsync.value?.position,
      onTap: onTap,
      onPlayTapped: onPlayTapped,
    );
  }
}
