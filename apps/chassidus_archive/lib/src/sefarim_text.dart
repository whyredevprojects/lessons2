import 'package:app_data/app_data.dart' show LoadFile;
import 'package:app_shell/app_shell.dart'
    show hiddenLanguagesProvider, interfaceWordsProvider, playbackProvider;
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:data_models/data_models.dart' show ContentNotFoundException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' as text;
import 'package:text_goals/text_goals.dart' show ChapterClass, ClassesOfChapter;
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';
import 'package:ui/ui.dart' show clockTime;

import 'archive_content.dart' show NameIn;
import 'archive_tree.dart' show ArchiveTree;
import 'catalog_index.dart';
import 'sefarim.dart';

/// The archive's sefarim, for the text reader: their words, and which classes
/// read which lines.
class SefarimText implements TextSource {
  SefarimText(this.index, this.books, this._load)
    : library = sefarimLibrary(books, englishWords),
      _chapters = chaptersOf(books) {
    for (final key in library.chapterKeys) {
      for (final row in _chapters[key]!.recordings) {
        (chaptersOfClass[index.catalog.recordings[row].id] ??= []).add(key);
      }
    }
  }

  final CatalogIndex index;
  final List<ArchiveBook> books;

  /// Its keys and order; its names are English ([_libraryIn]).
  final TextLibrary library;
  late final _hebrew = sefarimLibrary(
    books,
    lookupAppLocalizations(InterfaceLanguage.hebrew.locale),
  );

  TextLibrary _libraryIn(AppLocalizations words) =>
      words.isHebrew ? _hebrew : library;

  final LoadFile _load;
  final Map<String, BookChapter> _chapters;

  /// The chapters each class reads, in the sefer's order.
  final chaptersOfClass = <String, List<String>>{};

  /// The files read last. One has several chapters that follow each other.
  final _packs = <int, Future<Map<String, ChapterText>>>{};
  static const _kept = 6;

  Future<ChapterText> _text(String key) async {
    final chapter = _chapters[key];
    if (chapter == null) {
      throw ContentNotFoundException(kind: 'chapter', id: key);
    }
    final pack = _packs.remove(chapter.pack) ?? _read(chapter.pack);
    _packs[chapter.pack] = pack;
    if (_packs.length > _kept) _packs.remove(_packs.keys.first);
    return (await pack)[key]!;
  }

  Future<Map<String, ChapterText>> _read(int pack) async =>
      parseChapters(await _load(textsFile(pack)), (id) => _chapters[id]!);

  /// The lines that are notes in the text, of the chapters read so far.
  final _notes = <String>{};

  bool isNote(String lineId) => _notes.contains(lineId);

  /// The file [key]'s own study guides are in, if it has any.
  int? guidesPackOf(String key) => _chapters[key]?.guidesPack;

  ArchiveBook bookOf(String key) {
    final id = library.pathOfChapter(key).first.id;
    return books.firstWhere((b) => b.id == id);
  }

  @override
  Future<List<String>> chapterKeys() async => library.chapterKeys;

  @override
  Future<text.Chapter> chapter(String key) async {
    final lines = (await _text(key)).lines;
    _notes.addAll([
      for (final l in lines)
        if (l.isNote) l.id,
    ]);
    return [
      text.TextNode(
        children: [
          for (final l in lines) text.TextLine(id: l.id, text: l.text),
        ],
      ),
    ];
  }

  /// Of every language; [overrides] is what the reader sees.
  @override
  Future<text.ChapterAlignments?> chapterAlignments(String key) =>
      alignments(key, (_) => true, englishWords);

  /// The classes that read [key] and that [shows] lets through; all of them
  /// when it lets none through.
  List<Recording> classesOn(String key, bool Function(Recording) shows) {
    final all = [
      for (final row in _chapters[key]?.recordings ?? const <int>[])
        index.catalog.recordings[row],
    ];
    final shown = all.where(shows).toList();
    return shown.isEmpty ? all : shown;
  }

  /// Every line [r] reads, in every chapter, in the order it reads them.
  Future<List<({String chapter, String line, Reading at})>> readingsOf(
    Recording r,
  ) async {
    final all = <({String chapter, String line, Reading at})>[];
    for (final key in chaptersOfClass[r.id] ?? const <String>[]) {
      final chapter = await _text(key);
      for (final v in chapter.readings[r.index] ?? const <Reading>[]) {
        all.add((chapter: key, line: chapter.lines[v.line].id, at: v));
      }
    }
    return all..sort((a, b) => a.at.start.compareTo(b.at.start));
  }

  /// Less than this in another chapter first is not worth a word.
  static const _lead = Duration(minutes: 3);

  /// Where [key] is in each class on it that reads other chapters too, in
  /// words, and which classes are on the chapter beside it ([BookChapter.over]).
  Future<Map<String, ClassPart>> classParts(
    String key,
    AppLocalizations words,
  ) async {
    final chapter = _chapters[key];
    if (chapter == null) return const {};
    String name(String key) => isolated(_chapters[key]!.name.of(words));
    String time(Duration at) => ltr(clockTime(at));
    final parts = <String, ClassPart>{};
    for (final row in chapter.recordings) {
      final r = index.catalog.recordings[row];
      if ((chaptersOfClass[r.id]?.length ?? 0) < 2) continue;
      final on = chapter.over[row];
      final all = await readingsOf(r);
      final first = all.indexWhere((x) => x.chapter == key);
      if (first < 0) continue;
      final from = all[first].at.start;
      final String? note;
      if (first > 0) {
        final long = from - all.first.at.start >= _lead;
        note = on != null || long
            ? words.classLaterHere(name(on ?? all.first.chapter), time(from))
            : null;
      } else if (on != null) {
        final last = all.lastIndexWhere((x) => x.chapter == key);
        final until = last + 1 < all.length
            ? all[last + 1].at.start
            : all[last].at.end;
        note = words.classUntilHere(time(until), name(on));
      } else {
        note = null;
      }
      if (note != null) parts[r.id] = (note: note, beside: on != null);
    }
    return parts;
  }

  /// The [classesOn] [key], a series for each shiur, its classes in the order
  /// they go through the chapter. The shiurim that read the most of it come
  /// first: the reader starts with one of those while none is chosen.
  Future<text.ChapterAlignments?> alignments(
    String key,
    bool Function(Recording) shows,
    AppLocalizations words,
  ) async {
    final chapter = await _text(key);
    if (chapter.readings.isEmpty) return null;
    final classes = _inOrder(_chapters[key]!, chapter, classesOn(key, shows));
    final lectures = <text.ChapterAlignmentsLecture>[];
    final refs = <int, List<text.ChapterAlignmentsRef>>{};
    final opens = _chapters[key]!.opens.toSet();
    for (final (i, r) in classes.indexed) {
      final readings = chapter.readings[r.index]!;
      lectures.add(
        text.ChapterAlignmentsLecture(
          id: r.id,
          url: r.audioUrl,
          title: directed(r.title),
          seriesId: shiurIdOf(r),
          series: shiurOf(r, words),
          // Never shown: what the reader goes by from one shiur of a teacher
          // to another, and from the teacher a goal or an older version saved.
          teacher: r.speaker == null ? null : seriesIdOf(r),
          part: r.part?.toString() ?? '',
          durationSeconds: _seconds(r.duration ?? Duration.zero),
          alignment: '',
          // Only what comes before the class's first chapter is an
          // introduction to offer; a later one starts at its line.
          chapterStartSeconds: opens.contains(r.index)
              ? 0
              : _seconds(_first(readings)),
        ),
      );
      for (final v in readings) {
        (refs[v.line] ??= []).add(
          text.ChapterAlignmentsRef(
            lecture: i,
            startSeconds: _seconds(v.start),
            endSeconds: _seconds(v.end),
            confidence: 1,
          ),
        );
      }
    }
    return text.ChapterAlignments(
      chapter: key,
      lectures: lectures,
      lines: [
        for (final (i, l) in chapter.lines.indexed)
          if (refs[i] case final here?)
            text.ChapterAlignmentsLine(lineId: l.id, refs: here),
      ],
    );
  }

  static List<Recording> _inOrder(
    BookChapter at,
    ChapterText chapter,
    List<Recording> classes,
  ) {
    final shiurim = <String, List<Recording>>{};
    for (final r in classes) {
      (shiurim[shiurIdOf(r)] ??= []).add(r);
    }
    int lines(List<Recording> shiur) => {
      for (final r in shiur)
        for (final v in chapter.readings[r.index]!) v.line,
    }.length;
    final all = [for (final s in shiurim.values) (lines(s), s)];
    // Sorting isn't stable: ties stay in the catalog's order.
    final place = {for (final (i, r) in classes.indexed) r.index: i};
    all.sort((a, b) {
      final apart = _last(a.$2.first).compareTo(_last(b.$2.first));
      if (apart != 0) return apart;
      final most = b.$1.compareTo(a.$1);
      return most != 0
          ? most
          : place[a.$2.first.index]!.compareTo(place[b.$2.first.index]!);
    });
    final opens = at.opens.toSet();
    int begins(Recording r) => chapter.readings[r.index]!
        .map((v) => v.line)
        .reduce((a, b) => a < b ? a : b);
    return [
      for (final (_, shiur) in all)
        ...() {
          final own = [
            for (final r in shiur)
              if (!at.over.containsKey(r.index)) r.part,
          ];
          final numbered =
              !own.contains(null) && own.toSet().length == own.length;
          // What runs over from the chapter before leads up to the first part.
          int rank(Recording r) => !at.over.containsKey(r.index)
              ? 1
              : opens.contains(r.index)
              ? 2
              : 0;
          return shiur..sort((a, b) {
            for (final d in [
              rank(a) - rank(b),
              if (numbered && rank(a) == 1) a.part! - b.part!,
              begins(a) - begins(b),
            ]) {
              if (d != 0) return d;
            }
            return place[a.index]! - place[b.index]!;
          });
        }(),
    ];
  }

  /// The Rebbe is not the default among the teachers.
  static int _last(Recording r) => r.speaker?.isRebbe ?? false ? 1 : 0;

  /// The reader's series are the shiurim: a teacher, and which of the times
  /// they taught it where there were several. Saved on devices as the one
  /// picked, with [seriesIdOf]. Classes whose teacher isn't known are not one
  /// teacher's.
  static String shiurIdOf(Recording r) => r.speaker == null
      ? 'x.${r.group?.id ?? r.id}'
      : [seriesIdOf(r), ?r.round?.id].join('.r.');

  static String shiurOf(Recording r, AppLocalizations words) => [
    teacherOf(r, words),
    if (r.speaker == null)
      directed(r.group?.title ?? r.title)
    else
      ?r.round?.name.of(words),
  ].join(' · ');

  /// How the picker names a shiur, with its language where the listener has
  /// classes in several.
  SeriesLabel _label(Shiur shiur, AppLocalizations words, Set<String> hidden) {
    final classes = [
      for (final p in shiur.parts) index.catalog.recordings[index.byId[p.id]!],
    ];
    final r = classes.first;
    final languages = {for (final c in classes) ?c.language?.code};
    final several =
        SpokenLanguage.values.where((l) => !hidden.contains(l.code)).length > 1;
    return (
      teacher: r.speaker == null ? shiur.series.title : teacherOf(r, words),
      round: r.round?.name.of(words),
      detail: several && languages.length == 1
          ? words.languageName(languages.single)
          : null,
      order: r.round?.order ?? 0,
      apart: r.speaker?.isRebbe ?? false,
    );
  }

  /// Which words of [key]'s lines each class reads when.
  Future<Map<String, List<LineWords>>> words(String key) async {
    final chapter = await _text(key);
    // Nearly every line is shown as it is; finding a place in one that isn't
    // is slow, over the thousands of readings of a long chapter.
    final asIs = [
      for (final l in chapter.lines) cleanLineText(l.text) == l.text,
    ];
    LineWords wordsOf(int line, WordsRead w) {
      final TextLine(:id, :text) = chapter.lines[line];
      int place(int at) => asIs[line] ? at : cleanLineOffset(text, at);
      return LineWords(
        lineId: id,
        from: place(w.from),
        to: place(w.to),
        start: _seconds(w.start),
      );
    }

    return {
      for (final MapEntry(key: row, value: readings)
          in chapter.readings.entries)
        index.catalog.recordings[row].id: [
          for (final r in readings)
            for (final w in r.words) wordsOf(r.line, w),
        ]..sort((a, b) => a.start.compareTo(b.start)),
    };
  }

  /// A speaker as the goals keep them. Saved on devices.
  static String seriesIdOf(Recording r) => 'sp.${r.speaker?.id ?? 'none'}';

  static String teacherOf(Recording r, AppLocalizations words) =>
      (r.speaker?.name ?? ArchiveTree.unknownSpeaker).of(words);

  /// Chapter [key] as the interface names it.
  String nameOf(String key, AppLocalizations words) =>
      _libraryIn(words).fullName(key);

  static Duration _first(List<Reading> readings) =>
      readings.map((v) => v.start).reduce((a, b) => a < b ? a : b);

  static double _seconds(Duration d) =>
      d.inMicroseconds / Duration.microsecondsPerSecond;

  static bool _passes(Recording r, Set<String> hidden) =>
      !hidden.contains(r.language?.code);

  /// Known from the contents, for a goal of many chapters: opening each to
  /// find out would read whole sefarim. A teacher who gave a sefer more than
  /// once has a course for each of its series.
  ClassesOfChapter classesOfChapter(Ref ref) {
    final hidden = ref.watch(hiddenLanguagesProvider);
    final words = ref.watch(interfaceWordsProvider);
    return (key) async {
      return [
        for (final r in classesOn(key, (r) => _passes(r, hidden)))
          // Those whose speaker isn't known are not one teacher's.
          if (r.speaker case final speaker?)
            ChapterClass(
              id: r.id,
              seriesId: seriesIdOf(r),
              series: teacherOf(r, words),
              course: r.group?.id ?? r.id,
              seconds: (r.duration ?? Duration.zero).inSeconds,
              apart: speaker.isRebbe,
            ),
      ];
    };
  }

  int _count(String key, Set<String> hidden) => _chapters[key]!.recordings
      .where((row) => _passes(index.catalog.recordings[row], hidden))
      .length;

  /// Which classes the reader shows now: those in the listener's languages,
  /// and the one in the player whatever its language, where it reads one of
  /// the chapters [on] lets through. Watched only as far as it changes that.
  bool Function(Recording) watchShown(Ref ref, bool Function(String key) on) {
    final hidden = ref.watch(hiddenLanguagesProvider);
    final playing = ref.watch(
      playbackProvider.select((s) {
        final id = s.currentLecture?.id;
        final row = index.byId[id];
        return row == null ||
                _passes(index.catalog.recordings[row], hidden) ||
                !(chaptersOfClass[id]?.any(on) ?? false)
            ? null
            : id;
      }),
    );
    return (r) => _passes(r, hidden) || r.id == playing;
  }

  /// What gives the reader these classes, after `textReaderOverrides`.
  List<Override> get overrides => [
    ...textLibraryOverrides(
      (ref) => _libraryIn(ref.watch(interfaceWordsProvider)),
      classCount: (ref) {
        final hidden = ref.watch(hiddenLanguagesProvider);
        return (key) => _count(key, hidden);
      },
    ),
    // Known from the contents: the default opens every chapter to find out.
    lectureChaptersProvider.overrideWith((ref) async => chaptersOfClass),
    seriesFollowsClassProvider.overrideWithValue(true),
    seriesLabelProvider.overrideWith((ref) {
      final words = ref.watch(interfaceWordsProvider);
      final hidden = ref.watch(hiddenLanguagesProvider);
      return (shiur) => _label(shiur, words, hidden);
    }),
    classPartsProvider.overrideWith(
      (ref, key) => classParts(key, ref.watch(interfaceWordsProvider)),
    ),
    chapterWordsProvider.overrideWith((ref, key) => words(key)),
    chapterAlignmentsProvider.overrideWith(
      (ref, key) => alignments(
        key,
        watchShown(ref, (k) => k == key),
        ref.watch(interfaceWordsProvider),
      ),
    ),
  ];
}

/// Paragraphs, with where the chapter is over them, and under them the
/// edition's credit, which its license asks for.
class SefarimLayout extends TextLayout {
  const SefarimLayout(this.source);

  final SefarimText source;

  @override
  String get id => 'sefarim';

  @override
  Widget buildText(BuildContext context, ReaderTextScope scope) {
    final theme = Theme.of(context);
    final small = scope.textStyle.copyWith(fontSize: scope.fontSize * 0.82);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: ChapterPath(scope.chapterKey)),
        for (final group in chapterParagraphs(scope.chapter))
          for (final line in group.lines)
            Padding(
              padding: EdgeInsets.only(top: scope.fontSize * 0.45),
              child: scope.line(
                line,
                style: source.isNote(line.id) ? small : null,
              ),
            ),
        Padding(
          padding: const EdgeInsets.only(top: 32),
          child: Text(
            '${context.l10n.pick(en: 'Text', he: 'הטקסט')}: '
            '${ltr(creditOf(source.bookOf(scope.chapterKey)))}',
            textAlign: TextAlign.center,
            textDirection: context.l10n.isHebrew
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// The buttons on a class that open what it reads.
class SefarimPlugin extends LecturePagePlugin {
  const SefarimPlugin(this.source);

  final SefarimText source;

  /// A class on a whole sefer reads more than there is room for: these open
  /// its first ones, and the reader goes on from there.
  static const _most = 3;

  @override
  List<LectureLink> links(WidgetRef ref, LecturePageScope scope) => [
    for (final key
        in (source.chaptersOfClass[scope.lecture.id] ?? const <String>[]).take(
          _most,
        ))
      LectureLink(
        label: directed(
          source._libraryIn(ref.watch(interfaceWordsProvider)).fullName(key),
        ),
        icon: Icons.menu_book_outlined,
        location: TextRoutes.chapter(key),
        // The text plays and marks the lines of the class in the player:
        // this one, unless the listener is hearing something.
        onOpen: () {
          if (ref.read(playbackProvider).isPlaying) return;
          ref.read(textPlaybackProvider).selectClass(key, scope.lecture.id);
        },
      ),
  ];
}
