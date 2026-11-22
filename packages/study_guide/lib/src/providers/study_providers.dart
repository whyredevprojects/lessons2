import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_source.dart';
import '../logic/block_timeline.dart';
import '../logic/guide_choice.dart';
import '../logic/study_now.dart';
import '../model/study_chapter.dart';
import '../model/study_index.dart';

/// Where the guides come from; [StudyGuidePlugin] overrides it with the
/// app's source.
final studySourceProvider = Provider<StudySource>(
  (ref) => throw UnimplementedError(
    'Override studySourceProvider (StudyGuidePlugin does) with a StudySource',
  ),
  name: 'studySource',
);

/// The index of the published guides, read once per run (the cached copy
/// when there is one); null when it can't be read.
final studyIndexProvider = FutureProvider<StudyIndex?>(
  (ref) => ref.watch(studySourceProvider).index(),
  name: 'studyIndex',
);

/// Which guide chapter [key] shows, or why none ([chooseGuide]): for the
/// class in the player and the reader's teacher. Also the reason the
/// reading options give when there is none.
final studyGuideChoiceProvider = Provider.autoDispose
    .family<GuideChoice, String>((ref, key) {
      final index = ref.watch(studyIndexProvider);
      return chooseGuide(
        index: index.value,
        loading: index.isLoading,
        chapterKey: key,
        loadedLecture: ref.watch(
          playbackProvider.select((s) => s.currentLecture?.id),
        ),
        loadedReadsChapter: ref.watch(
          readerClassChoiceProvider(key).select((c) => c.chosen != null),
        ),
        teacherId: ref.watch(readerTeacherProvider(key).select((t) => t?.id)),
      );
    }, name: 'studyGuideChoice');

/// The guide file chapter [key] shows, or null: changes only when another
/// guide is chosen, not when the playing class moves within one.
final studyGuideRefProvider = Provider.autoDispose
    .family<StudyGuideRef?, String>(
      (ref, key) => switch (ref.watch(studyGuideChoiceProvider(key))) {
        GuideShown(:final guide) => guide,
        NoGuide() => null,
      },
      name: 'studyGuideRef',
    );

/// A guide loaded for the reader, with each class's timeline built once.
final class LoadedStudyGuide {
  LoadedStudyGuide(this.ref, this.chapter);

  final StudyGuideRef ref;
  final StudyChapter chapter;

  final _timelines = <String, BlockTimeline>{};

  /// Which block class [lectureId] is on, at any moment of it.
  BlockTimeline timelineOf(String lectureId) => _timelines.putIfAbsent(
    lectureId,
    () => BlockTimeline(chapter, lectureId),
  );
}

/// The guide chapter [key] shows, loaded; null when there is none or it
/// can't be read. Read when the guide is opened, and kept while it is
/// shown: a newer copy fetched meanwhile is what the next opening gets.
final studyGuideProvider = FutureProvider.autoDispose
    .family<LoadedStudyGuide?, String>((ref, key) async {
      final guide = ref.watch(studyGuideRefProvider(key));
      if (guide == null) return null;
      final chapter = await ref
          .watch(studySourceProvider)
          .chapter(guide.entry.file);
      return chapter == null ? null : LoadedStudyGuide(guide, chapter);
    }, name: 'studyGuide');

/// The timeline of the class in the player in the guide chapter [key]
/// shows, with the guide's index entry; null with follow along off, no
/// guide loaded, or a class the guide wasn't written from.
final _playingTimelineProvider = Provider.autoDispose
    .family<(BlockTimeline, StudyChapterEntry)?, String>((ref, key) {
      if (!ref.watch(textSettingsProvider.select((s) => s.followAlong))) {
        return null;
      }
      final choice = ref.watch(studyGuideChoiceProvider(key));
      if (choice is! GuideShown) return null;
      final playing = choice.playing;
      final guide = ref.watch(studyGuideProvider(key)).value;
      if (playing == null || guide == null || guide.ref != choice.guide) {
        return null;
      }
      return (guide.timelineOf(playing), guide.ref.entry);
    }, name: 'studyPlayingTimeline');

/// Where the class in the player is in the guide chapter [key] shows
/// ([studyNowAt]): its block, or past it where it reads on. Changes only
/// when the block does. Null with follow along off, or with no class of the
/// guide in the player.
final studyNowProvider = Provider.autoDispose.family<StudyNow?, String>((
  ref,
  key,
) {
  final playing = ref.watch(_playingTimelineProvider(key));
  if (playing == null) return null;
  final (timeline, entry) = playing;
  return ref.watch(
    playbackProvider.select(
      (s) => s.currentLecture?.id == timeline.lectureId
          ? studyNowAt(timeline, entry, secondsOf(s.position))
          : null,
    ),
  );
}, name: 'studyNow');

/// How far the class in the player is through its current block in the
/// guide chapter [key] shows (0 to 1; the block's rail), or null. Changes
/// with the position: only the current block's rail watches it.
final studyBlockProgressProvider = Provider.autoDispose.family<double?, String>(
  (ref, key) {
    final playing = ref.watch(_playingTimelineProvider(key));
    if (playing == null) return null;
    final (timeline, _) = playing;
    return ref.watch(
      playbackProvider.select(
        (s) => s.currentLecture?.id == timeline.lectureId
            ? timeline.currentAt(secondsOf(s.position))?.progress
            : null,
      ),
    );
  },
  name: 'studyBlockProgress',
);
