import 'package:app_shell/app_shell.dart'
    show hiddenLanguagesProvider, interfaceWordsProvider, playbackProvider;
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:chassidus_archive_snapshot/chassidus_archive_snapshot.dart';
import 'package:data_models/data_models.dart' show ContentNotFoundException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' as text;
import 'package:text_goals/text_goals.dart' show ChapterClass, ClassesOfChapter;
import 'package:text_library/text_library.dart';
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'archive_content.dart' show NameIn;
import 'archive_tree.dart' show ArchiveTree;
import 'catalog_index.dart';
import 'sefarim.dart';
import 'snapshot_files.dart';

/// The bundled sefarim, for the text reader: their words, and which classes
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

  final LoadAsset _load;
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
      parseChapters(await _load(textsAsset(pack)));

  /// The lines that are notes in the text, of the chapters read so far.
  final _notes = <String>{};

  bool isNote(String lineId) => _notes.contains(lineId);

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

  /// The classes on [key] that [shows] lets through, a series for each
  /// speaker; all of them when it lets none through.
  Future<text.ChapterAlignments?> alignments(
    String key,
    bool Function(Recording) shows,
    AppLocalizations words,
  ) async {
    final chapter = await _text(key);
    if (chapter.readings.isEmpty) return null;
    final all = [
      for (final row in _chapters[key]!.recordings)
        index.catalog.recordings[row],
    ];
    final shown = all.where(shows).toList();
    final classes = shown.isEmpty ? all : shown;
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
          seriesId: _seriesId(r),
          series: _speakerIn(r, words),
          part: '',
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
      final all = [
        for (final row in _chapters[key]?.recordings ?? const <int>[])
          index.catalog.recordings[row],
      ];
      final shown = [
        for (final r in all)
          if (_passes(r, hidden)) r,
      ];
      return [
        for (final r in shown.isEmpty ? all : shown)
          // Those whose speaker isn't known are not one teacher's.
          if (r.speaker case final speaker?)
            ChapterClass(
              id: r.id,
              seriesId: _seriesId(r),
              series: _speakerIn(r, words),
              course: r.group?.id ?? r.id,
              seconds: (r.duration ?? Duration.zero).inSeconds,
              apart: speaker.isRebbe,
            ),
      ];
    };
  }

  /// The reader's series are the speakers.
  static String _seriesId(Recording r) => 'sp.${r.speaker?.id ?? 'none'}';

  static String _speakerIn(Recording r, AppLocalizations words) =>
      (r.speaker?.name ?? ArchiveTree.unknownSpeaker).of(words);

  int _count(String key, Set<String> hidden) => _chapters[key]!.recordings
      .where((row) => _passes(index.catalog.recordings[row], hidden))
      .length;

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
    chapterAlignmentsProvider.overrideWith((ref, key) {
      final hidden = ref.watch(hiddenLanguagesProvider);
      // The class in the player is followed whatever its language. Watched
      // only as far as it changes what shows.
      final playing = ref.watch(
        playbackProvider.select((s) {
          final id = s.currentLecture?.id;
          final row = index.byId[id];
          return row == null ||
                  _passes(index.catalog.recordings[row], hidden) ||
                  !(chaptersOfClass[id]?.contains(key) ?? false)
              ? null
              : id;
        }),
      );
      return alignments(
        key,
        (r) => _passes(r, hidden) || r.id == playing,
        ref.watch(interfaceWordsProvider),
      );
    }),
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
