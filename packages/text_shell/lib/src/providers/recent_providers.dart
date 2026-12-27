import 'package:app_core/app_core.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/reading_history.dart';
import 'text_playback.dart';
import 'text_providers.dart';

part 'recent_providers.g.dart';

/// The chapters read, the latest first ([ReadingHistory]).
@Riverpod(keepAlive: true)
class RecentlyRead extends _$RecentlyRead {
  @override
  List<ReadChapter> build() =>
      ReadingHistory.read(ref.watch(textSettingsStoreProvider));

  Future<void> add(ReadChapter chapter) {
    state = ReadingHistory.add(state, chapter);
    return ReadingHistory.write(ref.read(textSettingsStoreProvider), state);
  }
}

/// A class listened to that reads a chapter of the text.
final class ListenedClass {
  const ListenedClass({
    required this.id,
    required this.title,
    required this.at,
    required this.chapterKey,
    required this.progress,
    required this.finished,
  });

  final String id;
  final String title;

  /// When it was last played.
  final DateTime at;

  /// The chapter the listener is up to in it: a class belongs to one, and so
  /// to one part of a library, even when it reads several.
  final String chapterKey;

  /// How much of it was heard (0 to 1); null when that isn't known.
  final double? progress;

  /// It was heard to its end, and not started again since.
  final bool finished;
}

/// The classes listened to that read the text, the latest first: app_core's
/// recents, with where each stopped in the text.
@riverpod
Future<List<ListenedClass>> recentlyListened(Ref ref) async {
  final user = ref.watch(userStateDataSourceProvider);
  final playback = ref.watch(textPlaybackProvider);
  // Where a class stopped is saved as the player lets go of it.
  ref.watch(playbackProvider.select((s) => s.currentLecture?.id));
  final (recents, chapters, completed) = await (
    ref.watch(recentsProvider.future),
    ref.watch(lectureChaptersProvider.future),
    ref.watch(completedLectureIdsProvider.future),
  ).wait;
  final out = <ListenedClass>[];
  for (final item in recents) {
    if (item.target case LectureUserTarget(:final id)
        when chapters[id]?.isNotEmpty ?? false) {
      final saved = await user.getPlaybackPosition(id);
      final position = saved?.position ?? Duration.zero;
      final length = saved?.duration ?? Duration.zero;
      out.add(
        ListenedClass(
          id: id,
          title: item.title,
          at: item.playedAt,
          chapterKey: await playback.chapterAt(id, chapters[id]!, position),
          progress: length > Duration.zero
              ? (position.inMilliseconds / length.inMilliseconds).clamp(0, 1)
              : null,
          // Its position is deleted when it ends, and saved again when it is
          // played again.
          finished: saved == null && completed.contains(id),
        ),
      );
    }
  }
  return out;
}
