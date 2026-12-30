import 'package:app_core/app_core.dart';
import 'package:l10n/l10n.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../data/line_words.dart';
import '../data/reading_history.dart';
import '../data/text_settings.dart';
import '../data/text_source.dart';
import '../reader/shiur.dart';
import 'recent_providers.dart';

part 'text_providers.g.dart';

/// The book. Must be overridden by the app (throws otherwise).
@Riverpod(keepAlive: true)
TextSource textSource(Ref ref) =>
    throw UnimplementedError('Override textSourceProvider with a TextSource');

/// Where [TextSettings] persist. Defaults to memory; the app overrides it
/// with [HiveTextSettingsStore].
@Riverpod(keepAlive: true)
TextSettingsStore textSettingsStore(Ref ref) => MemoryTextSettingsStore();

/// The book's title, shown in the app bar.
@Riverpod(keepAlive: true)
String textShellTitle(Ref ref) => ref.watch(interfaceWordsProvider).text;

/// How a chapter is named, by its key and its index in the book: the reader's
/// heading and links, the book's home. The app overrides it for a book whose
/// chapters don't simply count from 1.
@Riverpod(keepAlive: true)
ChapterName chapterName(Ref ref) {
  final words = ref.watch(interfaceWordsProvider);
  return (key, index) => words.chapterNumber(index + 1);
}

/// The chapter's number in the contents, or a letter or two in its place;
/// overridden along with [chapterName].
@Riverpod(keepAlive: true)
ChapterName chapterMark(Ref ref) =>
    (key, index) => '${index + 1}';

/// What the class picker says of the classes on a chapter that are not on it
/// alone, by class id. None by default; overridden by an app whose data says.
@Riverpod(keepAlive: true)
Future<Map<String, ClassPart>> classParts(Ref ref, String key) async =>
    const {};

/// Where a chapter is in a class that reads others too.
/// [note]: in words, such as "Introduction, then here from 20:55".
/// [beside]: the class is on the chapter before or after, and goes on into
/// this one; the picker lists it after those on the chapter.
typedef ClassPart = ({String? note, bool beside});

typedef ChapterName = String Function(String key, int index);

/// The book a chapter is of, where its name ([chapterName]) doesn't say;
/// null when it does. Overridden by an app of several books.
@Riverpod(keepAlive: true)
String? Function(String key) chapterBook(Ref ref) =>
    (key) => null;

/// Whether a class is known to learn a chapter that none is aligned to, so
/// that the contents don't say it has none. Overridden by an app whose
/// catalog knows of such classes.
@Riverpod(keepAlive: true)
bool Function(String key) chapterHasUnalignedClass(Ref ref) =>
    (key) => false;

/// What the reader calls the choice between a chapter's series of classes;
/// overridden by an app whose series differ in something else (the
/// language, say).
@Riverpod(keepAlive: true)
SeriesWording seriesWording(Ref ref) =>
    SeriesWording.shiurim(ref.watch(interfaceWordsProvider));

/// Whether the reader's series is the chosen class's, over the one picked.
/// Overridden by an app whose catalog leads to a class on a text from many
/// places: there, the class says whose it is. By default the pick stands, and
/// a class of another series is offered beside its own.
@Riverpod(keepAlive: true)
bool seriesFollowsClass(Ref ref) => false;

/// The reader's words for a class series, the one picked and the others: by
/// default, each is a shiur ([SeriesWording.shiurim]): one teacher's one time
/// through the text.
final class SeriesWording {
  const SeriesWording({
    required this.name,
    required this.another,
    required this.noneOnLine,
    required this.noneOnChapter,
  });

  SeriesWording.shiurim(AppLocalizations words)
    : name = words.chooseShiur,
      another = words.anotherShiur,
      noneOnLine = words.noneOnLine,
      noneOnChapter = words.noneOnChapter;

  /// What is being picked.
  final String name;

  /// A series other than the one picked, when its own title isn't known.
  final String another;

  /// On a line, or a chapter, that only another series reads.
  final String noneOnLine;
  final String noneOnChapter;
}

/// How the shiur picker names a series: the [teacher] it is listed under,
/// and among several of theirs which it is ([round]). [detail]: something
/// more to tell it apart by, such as its language. [order]: its place among
/// the teacher's; the data's order decides between equals. [apart]: its teacher
/// stands before the others.
typedef SeriesLabel = ({
  String teacher,
  String? round,
  String? detail,
  int order,
  bool apart,
});

/// Names a chapter's series for the picker. By default from the series
/// itself; overridden by an app whose data says more.
@Riverpod(keepAlive: true)
SeriesLabel Function(Shiur shiur) seriesLabel(Ref ref) =>
    (s) => (
      teacher: s.series.teacher ?? s.series.title,
      round: s.series.teacher == null ? null : s.series.title,
      detail: null,
      order: 0,
      apart: false,
    );

@Riverpod(keepAlive: true)
class TextSettingsNotifier extends _$TextSettingsNotifier {
  @override
  TextSettings build() => ref.watch(textSettingsStoreProvider).read();

  Future<void> _set(TextSettings s) async {
    state = s;
    await ref.read(textSettingsStoreProvider).write(s);
  }

  /// Saves the teacher picked in the reader: the series and, when known,
  /// its teacher (see [TextSettings.preferredTeacher]).
  Future<void> setPreferredSeries(String? seriesId, {String? teacher}) => _set(
    state.copyWith(
      preferredSeriesId: () => seriesId,
      preferredTeacher: () => seriesId == null ? null : teacher,
    ),
  );

  /// Fills in the saved series' teacher from [here] (a chapter's series)
  /// when it was saved without one and that series is among them.
  Future<void> learnTeacher(List<ChapterSeries> here) async {
    final id = state.preferredSeriesId;
    if (id == null || state.preferredTeacher != null) return;
    for (final s in here) {
      if (s.id == id && s.teacher != null) {
        await _set(state.copyWith(preferredTeacher: () => s.teacher));
        return;
      }
    }
  }

  Future<void> setFollowAlong(bool on) => _set(state.copyWith(followAlong: on));

  Future<void> setFontScale(double scale) =>
      _set(state.copyWith(fontScale: scale.clamp(0.7, 2.0)));

  /// Saves the place read, here and as the latest of [recentlyReadProvider].
  Future<void> setLastRead(ReadingPlace place) => Future.wait([
    if (place != state.lastRead) _set(state.copyWith(lastRead: () => place)),
    ref
        .read(recentlyReadProvider.notifier)
        .add(ReadChapter(place, at: DateTime.now())),
  ]);
}

/// Chapter keys in reading order.
@Riverpod(keepAlive: true)
Future<List<String>> chapterKeys(Ref ref) =>
    ref.watch(textSourceProvider).chapterKeys();

/// The chapters [key]'s reader goes back and on to, in order: all of them by
/// default. Overridden by an app of several books, for each to end at its
/// last chapter.
@Riverpod(keepAlive: true)
Future<List<String>> siblingChapterKeys(Ref ref, String key) =>
    ref.watch(chapterKeysProvider.future);

@Riverpod(keepAlive: true)
Future<Chapter> chapter(Ref ref, String key) =>
    ref.watch(textSourceProvider).chapter(key);

/// Which classes read which lines of a chapter; null when none is aligned.
@Riverpod(keepAlive: true)
Future<ChapterAlignments?> chapterAlignments(Ref ref, String key) =>
    ref.watch(textSourceProvider).chapterAlignments(key);

/// Which words of [key]'s lines each class reads when, by class id, each in
/// the order it reads them; the reader marks them and follows them through a
/// line taller than the screen. None by default; overridden by an app whose
/// data says.
@Riverpod(keepAlive: true)
Future<Map<String, List<LineWords>>> chapterWords(Ref ref, String key) async =>
    const {};

/// Every aligned class's chapters, in reading order: lecture id → chapter
/// keys. A class that reads across a chapter boundary has two.
@Riverpod(keepAlive: true)
Future<Map<String, List<String>>> lectureChapters(Ref ref) async {
  final keys = await ref.watch(chapterKeysProvider.future);
  final out = <String, List<String>>{};
  for (final key in keys) {
    final data = await ref.watch(chapterAlignmentsProvider(key).future);
    if (data == null) continue;
    for (final l in data.lectures) {
      (out[l.id] ??= []).add(key);
    }
  }
  return out;
}

/// The chapter the listener is following along in: set when a class is
/// played from the text. Autoplay next stays in it, and the mini player
/// opens it.
@Riverpod(keepAlive: true)
class FollowedChapter extends _$FollowedChapter {
  @override
  String? build() => null;

  // ignore: use_setters_to_change_properties
  void set(String? key) => state = key;
}

/// The chapter a class is followed in, of its aligned [chapters] (reading
/// order): [followed] when the class reads it, else its first; null when it
/// reads none. The follow-along's rule; autoplay next goes on in the
/// chapter where the class ends instead (`endingAlignment`).
String? chapterFor(List<String> chapters, String? followed) =>
    chapters.contains(followed) ? followed : chapters.firstOrNull;

/// Where [lectureId] is followed: the chapter [chapterFor] picks (from the
/// followed chapter), that chapter's alignments, and the class's index in
/// them (null when the chapter has none or lacks the class). Null when the
/// class reads no chapter.
Future<({String key, ChapterAlignments? data, int? index})?> followedAlignment(
  Ref ref,
  String lectureId,
) async {
  final chapters =
      (await ref.read(lectureChaptersProvider.future))[lectureId] ??
      const <String>[];
  final key = chapterFor(chapters, ref.read(followedChapterProvider));
  if (key == null) return null;
  final data = await ref.read(chapterAlignmentsProvider(key).future);
  return (key: key, data: data, index: data?.lectureIndex(lectureId));
}
