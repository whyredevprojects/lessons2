import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart'
    show ChapterAlignmentsIndex, ChapterSeries;
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../data/study_settings.dart';
import '../data/study_source.dart';
import '../logic/audio_anchors.dart';
import '../logic/block_timeline.dart';
import '../logic/class_starts.dart';
import '../logic/guide_choice.dart';
import '../logic/study_now.dart';
import '../logic/study_tiers.dart';
import '../model/study_model.dart';

/// Where the guides come from; [StudyGuidePlugin] overrides it with the
/// app's source.
final studySourceProvider = Provider<StudySource>(
  (ref) => throw UnimplementedError(
    'Override studySourceProvider (StudyGuidePlugin does) with a StudySource',
  ),
  name: 'studySource',
);

/// Both published indexes ([StudyTiers]), read once per run (the cached
/// copies when there are some).
final studyTiersProvider = FutureProvider<StudyTiers>((ref) async {
  final source = ref.watch(studySourceProvider);
  final (public, advanced) = await (
    source.index(),
    source.advancedIndex(),
  ).wait;
  return StudyTiers(public: public, advanced: advanced);
}, name: 'studyTiers');

/// Whether the advanced series' guides are shown: unlocked, and their
/// option on.
final studyAdvancedShownProvider = Provider<bool>(
  (ref) =>
      ref.watch(studyAdvancedUnlockedPref.provider) &&
      ref.watch(studyAdvancedPref.provider),
  name: 'studyAdvancedShown',
);

/// The index the reader chooses guides from ([StudyTiers.indexFor]): the
/// public series, and the advanced ones while shown. Derived without a
/// fetch, so turning the advanced series on or off neither reads the
/// indexes again nor passes through loading. Its value is null when it
/// can't be read.
final studyIndexProvider = Provider<AsyncValue<StudyIndex?>>(
  (ref) => ref
      .watch(studyTiersProvider)
      .whenData(
        (tiers) =>
            tiers.indexFor(withAdvanced: ref.watch(studyAdvancedShownProvider)),
      ),
  name: 'studyIndex',
);

final _libraryIndexProvider = FutureProvider.autoDispose
    .family<StudyIndex?, String>(
      (ref, key) async => switch (ref.watch(studySourceProvider)) {
        final LibraryStudySource library => library.indexOf(key),
        _ => null,
      },
      name: 'studyLibraryIndex',
    );

/// The index chapter [key]'s guide is chosen from: the chapter's own from a
/// [LibraryStudySource], else the whole one ([studyIndexProvider]).
final studyChapterIndexProvider = Provider.autoDispose
    .family<AsyncValue<StudyIndex?>, String>(
      (ref, key) => ref.watch(studySourceProvider) is LibraryStudySource
          ? ref.watch(_libraryIndexProvider(key))
          : ref.watch(studyIndexProvider),
      name: 'studyChapterIndex',
    );

/// Whether a chapter the reader's teacher has no guide of shows another
/// teacher's ([StudyGuidePlugin.anyTeacher]).
final studyAnyTeacherProvider = Provider<bool>(
  (ref) => false,
  name: 'studyAnyTeacher',
);

/// The catalog series whose guide chapter [key] shows when the reader has no
/// teacher there, because no class reads its lines; none unless the app
/// says ([StudyGuidePlugin.defaultSeries]).
final studyDefaultSeriesProvider = Provider.autoDispose.family<String?, String>(
  (ref, key) => null,
  name: 'studyDefaultSeries',
);

/// The reader's shiur on chapter [key], then its teacher's others there.
List<String> _seriesOf(Ref ref, String key) {
  final own = ref.watch(readerTeacherProvider(key));
  if (own == null) return [?ref.watch(studyDefaultSeriesProvider(key))];
  final here = ref.watch(chapterFollowIndexProvider(key)).value?.data.series;
  return [
    own.id,
    if (own.teacher case final teacher?)
      for (final s in here ?? const <ChapterSeries>[])
        if (s.teacher == teacher && s.id != own.id) s.id,
  ];
}

/// Which guide chapter [key] shows, or why none ([chooseGuide]): for the
/// class in the player and the reader's teacher. Also the reason the
/// reading options give when there is none.
final studyGuideChoiceProvider = Provider.autoDispose
    .family<GuideChoice, String>((ref, key) {
      final index = ref.watch(studyChapterIndexProvider(key));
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
        seriesIds: _seriesOf(ref, key),
        // Not before the chapter's classes are known: whose they are, and
        // whether the one in the player reads it, come first.
        anyTeacher:
            ref.watch(studyAnyTeacherProvider) &&
            ref.watch(
              chapterFollowIndexProvider(key)
                  .select((i) => i.hasValue || i.hasError),
            ),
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
  LoadedStudyGuide(this.ref, this.chapter, {this.notices = const {}});

  final StudyGuideRef ref;
  final StudyGuide chapter;

  /// What to say above it, by class ([LibraryStudySource.notices]).
  final Map<String, String> notices;

  final _timelines = <String, BlockTimeline>{};
  final _phraseTimelines = <String, PhraseTimeline>{};

  /// Which block class [lectureId] is on, at any moment of it.
  BlockTimeline timelineOf(String lectureId) => _timelines.putIfAbsent(
    lectureId,
    () => BlockTimeline(chapter, lectureId),
  );

  /// Which phrases class [lectureId] is saying, at any moment of it.
  PhraseTimeline phraseTimelineOf(String lectureId) => _phraseTimelines
      .putIfAbsent(lectureId, () => PhraseTimeline(chapter, lectureId));
}

/// The guide chapter [key] shows, loaded; null when there is none or it
/// can't be read. Read when the guide is opened, and kept while it is
/// shown: a newer copy fetched meanwhile is what the next opening gets.
final studyGuideProvider = FutureProvider.autoDispose
    .family<LoadedStudyGuide?, String>((ref, key) async {
      final guide = ref.watch(studyGuideRefProvider(key));
      if (guide == null) return null;
      final source = ref.watch(studySourceProvider);
      final chapter = await source.chapter(guide.entry.path);
      if (chapter == null) return null;
      return LoadedStudyGuide(
        guide,
        chapter,
        notices: source is LibraryStudySource
            ? await source.notices(guide.entry.path)
            : const {},
      );
    }, name: 'studyGuide');

/// The classes of the guide chapter [key] shows that talk well before
/// their first block there, by that block ([guideClassStarts]): each gets
/// a "Start of class" row above it. Empty until the guide and the
/// chapter's alignments are loaded.
final studyClassStartsProvider = Provider.autoDispose
    .family<Map<int, ClassStart>, String>((ref, key) {
      final guide = ref.watch(studyGuideProvider(key)).value;
      final index = ref.watch(chapterFollowIndexProvider(key)).value;
      if (guide == null || index == null) return const {};
      final choice = ref.watch(studyGuideChoiceProvider(key));
      return guideClassStarts(
        guide.chapter,
        index.data,
        guide.timelineOf,
        playing: choice is GuideShown ? choice.playing : null,
      );
    }, name: 'studyClassStarts');

/// The timeline of the class in the player in the guide chapter [key]
/// shows, with the guide's index entry; null with follow along off, no
/// guide loaded, or a class the guide wasn't written from.
final _playingTimelineProvider = Provider.autoDispose
    .family<(LoadedStudyGuide, BlockTimeline, StudyIndexChapter)?, String>((
      ref,
      key,
    ) {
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
      return (guide, guide.timelineOf(playing), guide.ref.entry);
    }, name: 'studyPlayingTimeline');

/// Where the class in the player is in the guide chapter [key] shows
/// ([studyNowAt]): its block, or past it where it reads on. Changes only
/// when the block does. Null with follow along off, or with no class of the
/// guide in the player. While the player is loading or seeking a class,
/// what was shown is held ([_HeldWhilePending]).
final studyNowProvider = NotifierProvider.autoDispose
    .family<StudyNowNotifier, StudyNow?, String>(
      StudyNowNotifier.new,
      name: 'studyNow',
    );

/// How far the class in the player is through its current block in the
/// guide chapter [key] shows (0 to 1; the block's rail), or null. Changes
/// with the position: only the current block's rail watches it. Held, like
/// [studyNowProvider], while the player is loading or seeking a class.
final studyBlockProgressProvider = NotifierProvider.autoDispose
    .family<StudyBlockProgressNotifier, double?, String>(
      StudyBlockProgressNotifier.new,
      name: 'studyBlockProgress',
    );

/// The phrases of the guide chapter [key] shows that the class in the
/// player is saying now ([PhraseTimeline.at]): highlighted over the lines
/// being read. Null when there are none; held, like
/// [studyNowProvider], while the player is loading or seeking a class.
final studyPhrasesSaidProvider = NotifierProvider.autoDispose
    .family<StudyPhrasesSaidNotifier, PhrasesSaid?, String>(
      StudyPhrasesSaidNotifier.new,
      name: 'studyPhrasesSaid',
    );

/// Whether the player's position for the class it holds is not yet where
/// it will play from: a class loading (or buffering), or, while playing,
/// still at zero, which is what app_core reads until a newly loaded class's
/// start is in place.
bool isPositionPending(PlaybackState s) =>
    s.isLoading || (s.isPlaying && s.position == Duration.zero);

/// A value of the class in the player at its position in the guide chapter
/// [chapterKey] shows ([at]), held while the position is pending
/// ([isPositionPending]): a block play of a class not yet loaded first
/// reads that class at zero (its intro, the first block) until the seek
/// lands, which would mark that block and scroll to it, then back. The
/// value held is the last one shown in the same guide; none after a change
/// of guide.
abstract class _HeldWhilePending<T> extends Notifier<T?> {
  _HeldWhilePending(this.chapterKey);

  final String chapterKey;

  T? _held;
  StudyIndexChapter? _heldIn;

  T? at(
    LoadedStudyGuide guide,
    BlockTimeline timeline,
    StudyIndexChapter entry,
    double seconds,
  );

  @override
  T? build() {
    final playing = ref.watch(_playingTimelineProvider(chapterKey));
    if (playing == null) return _hold(null, null);
    final (guide, timeline, entry) = playing;
    final (pending, value) = ref.watch(
      playbackProvider.select((s) {
        if (s.currentLecture?.id != timeline.lectureId) return (false, null);
        if (isPositionPending(s)) return (true, null);
        return (false, at(guide, timeline, entry, secondsOf(s.position)));
      }),
    );
    if (pending) return identical(entry, _heldIn) ? _held : _hold(null, null);
    return _hold(value, entry);
  }

  T? _hold(T? value, StudyIndexChapter? entry) {
    _held = value;
    _heldIn = value == null ? null : entry;
    return value;
  }
}

/// [studyNowProvider]'s notifier.
class StudyNowNotifier extends _HeldWhilePending<StudyNow> {
  StudyNowNotifier(super.chapterKey);

  @override
  StudyNow? at(
    LoadedStudyGuide guide,
    BlockTimeline timeline,
    StudyIndexChapter entry,
    double seconds,
  ) => studyNowAt(timeline, entry, seconds);
}

/// [studyBlockProgressProvider]'s notifier.
class StudyBlockProgressNotifier extends _HeldWhilePending<double> {
  StudyBlockProgressNotifier(super.chapterKey);

  @override
  double? at(
    LoadedStudyGuide guide,
    BlockTimeline timeline,
    StudyIndexChapter entry,
    double seconds,
  ) => timeline.currentAt(seconds)?.progress;
}

/// [studyPhrasesSaidProvider]'s notifier.
class StudyPhrasesSaidNotifier extends _HeldWhilePending<PhrasesSaid> {
  StudyPhrasesSaidNotifier(super.chapterKey);

  @override
  PhrasesSaid? at(
    LoadedStudyGuide guide,
    BlockTimeline timeline,
    StudyIndexChapter entry,
    double seconds,
  ) => switch (guide.phraseTimelineOf(timeline.lectureId).at(seconds)) {
    final said when said.isEmpty => null,
    final said => said,
  };
}
