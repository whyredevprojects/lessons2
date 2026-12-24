import 'package:app_shell/lecture_page_plugin.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seforim_offline/seforim_offline.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' as text;
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

/// The part of the Tanya the series learn, Likkutei Amarim: its foreword,
/// then its chapters.
///
/// A chapter's key is in links and saved on devices, so it never changes.
abstract final class TanyaChapters {
  static const foreword = 'foreword';
  static const count = 53;

  static String key(int chapter) => 'chapter-$chapter';

  static final List<String> keys = List.unmodifiable([
    foreword,
    for (var i = 1; i <= count; i++) key(i),
  ]);

  /// The chapter number in [key]; null for the foreword and anything else.
  static int? number(String key) {
    final i = keys.indexOf(key);
    return i < 1 ? null : i;
  }

  static String name(String key) => switch (number(key)) {
    final n? => 'Tanya, Perek $n',
    null => 'Tanya, Hakdamah',
  };
}

/// The Tanya bundled in `seforim_offline`, for the text reader. No class is
/// aligned to its lines yet, so none plays or is followed from it.
class TanyaTextSource implements TextSource {
  TanyaTextSource(this._library);

  final SeforimLibrary _library;

  late final Future<Book> _book = _library.book(Sefer.tanya);
  late final Future<Part> _chapters = _part('part-i-likkutei-amarim');

  /// The lines printed small: the author's notes (הגהה).
  final _notes = <String>{};

  bool isNote(String lineId) => _notes.contains(lineId);

  Future<Part> _part(String id) async => _library.part((await _book).part(id));

  @override
  Future<List<String>> chapterKeys() async => TanyaChapters.keys;

  @override
  Future<text.Chapter> chapter(String key) async {
    final Section section;
    if (key == TanyaChapters.foreword) {
      section = (await _part('part-i-likkutei-amarim-compilers-foreword'))
          .sections
          .single;
    } else {
      final number = TanyaChapters.number(key);
      if (number == null) {
        throw ContentNotFoundException(kind: 'chapter', id: key);
      }
      section = (await _chapters).section(number);
    }
    _notes.addAll([
      for (final l in section.lines)
        // A note is a line of its own, small from end to end.
        if (l.small case [(start: 0, :final end)] when end == l.text.length)
          l.id,
    ]);
    return [
      text.TextNode(
        children: [
          for (final l in section.lines) text.TextLine(id: l.id, text: l.text),
        ],
      ),
    ];
  }

  @override
  Future<text.ChapterAlignments?> chapterAlignments(String key) async => null;
}

/// Paragraphs, the notes smaller as in print, and the edition's credit,
/// which its license (CC BY-NC) asks for.
class TanyaLayout extends TextLayout {
  const TanyaLayout(this.source);

  final TanyaTextSource source;

  @override
  String get id => 'tanya';

  @override
  Widget buildText(BuildContext context, ReaderTextScope scope) {
    final theme = Theme.of(context);
    final small = scope.textStyle.copyWith(fontSize: scope.fontSize * 0.82);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            'Text: $tanyaCredit',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

const tanyaCredit = 'Kehot Publication Society, from Sefaria (CC BY-NC)';

/// The button on a Tanya class that opens the chapter it learns.
class TanyaTextPlugin extends LecturePagePlugin {
  TanyaTextPlugin(EmunasCatalog catalog) : _chapters = tanyaChapters(catalog);

  final Map<String, String> _chapters;

  @override
  List<LectureLink> links(WidgetRef ref, LecturePageScope scope) => [
    if (_chapters[scope.lecture.id] case final key?)
      LectureLink(
        label: 'Open ${TanyaChapters.name(key)}',
        icon: Icons.menu_book_outlined,
        location: TextRoutes.chapter(key),
      ),
  ];
}

const _series = {'tanya-en', 'tanya-yi'};

/// The chapter each class of the Tanya series opens, by class id: the first
/// one the catalog names for it ("א-ב" opens chapter 1), but for [_heard].
Map<String, String> tanyaChapters(EmunasCatalog catalog) {
  final out = <String, String>{};
  void walk(Iterable<EmunasItem> items) {
    for (final item in items) {
      if (item is! EmunasGroup) continue;
      if (_series.contains(item.id)) {
        for (final c in item.classes) {
          final key =
              _heard[c.id] ??
              (c.perek == null ? null : tanyaChapterKey(c.perek!));
          if (key != null) out[c.id] = key;
        }
      }
      walk(item.items);
    }
  }

  for (final area in catalog.areas) {
    walk(area.items);
  }
  return out;
}

/// The classes whose chapter the catalog doesn't name, or names wrongly, by
/// the one they start in. Their notes and a match of the recording's
/// transcript to the text agree on it (for the last, the notes alone).
final _heard = {
  // The catalog names another.
  'en-tanya-en-33': TanyaChapters.key(15),
  'en-tanya-en-35': TanyaChapters.key(16),
  'yi-tanya-1-10': TanyaChapters.key(3),
  'yi-tanya-1-15': TanyaChapters.key(4),
  'yi-tanya-1-26': TanyaChapters.key(9),
  'yi-tanya-1-31': TanyaChapters.key(15),
  'yi-tanya-1-32': TanyaChapters.key(14),
  'yi-tanya-1-37': TanyaChapters.key(18),
  // It names none.
  'en-tanya-en-10': TanyaChapters.key(4),
  'en-tanya-en-29': TanyaChapters.key(13),
  'en-tanya-en-30': TanyaChapters.key(13),
  'en-tanya-en-37': TanyaChapters.key(18),
  'en-tanya-en-38': TanyaChapters.key(18),
  'en-tanya-en-40': TanyaChapters.key(25),
  'en-tanya-en-unc-43': TanyaChapters.key(26),
};

/// The first chapter the catalog's [perek] names, such as `ב`, `ו-ז`,
/// `י"ז וי"ח` or `הקדמה`; null when it names none.
String? tanyaChapterKey(String perek) {
  final first = perek.trim().split(RegExp(r'[\s\-־–]+')).first;
  if (first == 'הקדמה') return TanyaChapters.foreword;
  final letters = first.replaceAll(RegExp('["\'”“״׳]'), '');
  var number = 0;
  for (final letter in letters.split('')) {
    final value = _values[letter];
    if (value == null) return null;
    number += value;
  }
  return number < 1 || number > TanyaChapters.count
      ? null
      : TanyaChapters.key(number);
}

const _values = {
  'א': 1, 'ב': 2, 'ג': 3, 'ד': 4, 'ה': 5, 'ו': 6, 'ז': 7, 'ח': 8, 'ט': 9, //
  'י': 10, 'כ': 20, 'ל': 30, 'מ': 40, 'נ': 50,
};
