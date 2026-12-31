import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:class_search/class_search.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter/widgets.dart' show BuildContext;

import 'archive_content.dart';
import 'catalog_index.dart';
import 'scope.dart';

/// The archive's search by meaning, in the chassidus-archive repository
/// (`sites/apps/search`).
final searchServer = Uri.parse('https://search.shiurim.torahlearningtools.com');

/// The archive's search: names and titles from the catalog, what is said
/// inside the classes from the [meaning] server. It leaves out the languages
/// that [content] does.
class ArchiveSearch implements ClassSearchSource {
  ArchiveSearch(this.content, {required this.names, required this.meaning});

  final ArchiveContent content;
  final CatalogNames names;
  final MeaningSearch meaning;

  static const _mostPages = 5;

  bool _shows(Recording r) => !content.hidden.contains(r.language?.code);

  /// The server searches the classes that have notes. Those in a language that
  /// is hidden count too: it is how far the archive has come.
  @override
  late final ({int inside, int all}) covered = (
    inside: content.index.catalog.recordings
        .where((r) => r.notesPack != null)
        .length,
    all: content.index.catalog.recordings.length,
  );

  @override
  List<FoundPage> pages(String text) => [
    for (final page in names.pages(text))
      if (content.classesUnder(page.target).length case final count
          when count > 0)
        FoundPage(
          target: page.target,
          title: page.name.of(content.words),
          count: count,
        ),
  ].take(_mostPages).toList();

  @override
  FoundClasses classes(String text) {
    final recordings = content.index.catalog.recordings;
    final rows = [
      for (final row in names.classes(text))
        if (_shows(recordings[row])) row,
    ];
    return FoundClasses(rows.length, (i) => content.lectureAt(rows[i]));
  }

  @override
  Future<List<FoundMoment>> moments(String text) async => [
    for (final part in await meaning.near(text))
      if (_moment(content, part) case final moment?)
        if (_shows(
          content.index.catalog.recordings[content.index.rowOf(part.id)!],
        ))
          moment,
  ];
}

/// Null when the server knows a class that came after this version's catalog.
FoundMoment? _moment(ArchiveContent content, NearPart part) =>
    switch (content.index.rowOf(part.id)) {
      final row? => FoundMoment(
        lecture: content.lectureAt(row),
        at: part.at,
        title: Bilingual(part.en, part.he).of(content.words),
      ),
      null => null,
    };

/// The archive's answers with AI, for the account signed in to the app.
class ArchiveAnswers implements ClassAnswers {
  ArchiveAnswers(this.content, this.answers, {required this.openSignIn});

  final ArchiveContent content;
  final MeaningAnswers answers;
  final void Function(BuildContext context) openSignIn;

  @override
  Future<AnswersNow?> now() => answers.now();

  /// A source in a language the listener hides stays: the answer rests on it.
  @override
  Future<ClassAnswer> ask(String text) async =>
      _answer(await answers.ask(text));

  @override
  Future<List<SavedAnswer>> saved() async => [
    for (final (:question, :reported, :answer) in await answers.saved())
      if (answer.saved case (:final id, :final at))
        SavedAnswer(
          id: id,
          at: at,
          question: question,
          reported: reported,
          answer: _answer(answer),
        ),
  ];

  @override
  Future<bool> deleteSaved(int? id) => answers.deleteSaved(id);

  @override
  Future<Uri?> share(int id) => answers.share(id);

  @override
  Future<bool> unshare(int id) => answers.unshare(id);

  ClassAnswer _answer(WrittenAnswer written) {
    final (:paragraphs, :sources, :key, :saved, :link) = written;
    return ClassAnswer(
      key: key,
      saved: saved,
      link: link,
      paragraphs: paragraphs,
      sources: [
        for (final (:number, :part) in sources)
          AnswerSource(
            number: number,
            at: part.at,
            title: Bilingual(part.en, part.he).of(content.words),
            moment: _moment(content, part),
          ),
      ],
    );
  }

  @override
  Future<bool> report(String text, String key) => answers.report(text, key);

  @override
  String get contact => 'admin@torahlearningtools.com';

  @override
  Uri get ownAi => Uri.parse('https://shiurim.torahlearningtools.com/ai');

  @override
  void signIn(BuildContext context) => openSignIn(context);
}

/// The names in the catalog, for finding them by any of their words in either
/// language, or by how a word begins.
class CatalogNames {
  CatalogNames(this._index);

  final CatalogIndex _index;

  /// Of the subjects, those whose name says what they are by itself. A
  /// chapter's or a year's is one of many alike.
  static const _facets = {
    'rebbe',
    'work',
    'piece',
    'chumash',
    'parsha',
    'calendar',
    'topic',
    'person',
  };

  late final _pages = [
    for (final s in _index.catalog.speakers)
      _Page(
        UserTarget.navigationTag(Scope.speakerId(s.id)),
        s.name,
        _index.rowsOfSpeaker(s.id).length,
      ),
    for (final s in _index.catalog.subjects)
      if (_facets.contains(s.facet))
        _Page(
          UserTarget.navigationTag(s.id),
          s.name,
          _index.rowsOfSubject(s).length,
        ),
    for (final g in _index.catalog.groups)
      _Page(
        UserTarget.series(g.id),
        Bilingual(null, g.title),
        g.recordings.length,
      ),
  ];

  /// Of each class: its title, and who gives it.
  late final _classes = [
    for (final r in _index.catalog.recordings)
      (plainText(r.title), _speakers[r.speaker?.id] ?? ''),
  ];
  late final _speakers = {
    for (final s in _index.catalog.speakers) s.id: _plainName(s.name),
  };

  /// Those with every word of [text], a name that is just it first, then by
  /// how many classes they have.
  Iterable<({UserTarget target, Bilingual name})> pages(String text) {
    final words = _words(text);
    if (words.isEmpty) return const [];
    final whole = plainText(text);
    final found = [
      for (final p in _pages)
        if (words.every(p.plain.contains)) p,
    ];
    int rank(_Page p) =>
        plainText(p.name.en ?? '') == whole ||
            plainText(p.name.he ?? '') == whole
        ? 0
        : 1;
    found.sort((a, b) {
      final byName = rank(a).compareTo(rank(b));
      return byName != 0 ? byName : b.count.compareTo(a.count);
    });
    return found.map((p) => (target: p.target, name: p.name));
  }

  /// The places in the catalog of the classes with every word of [text] in
  /// their title; then those with some there and the others in the teacher's
  /// name.
  List<int> classes(String text) {
    final words = _words(text);
    if (words.isEmpty) return const [];
    final first = <int>[];
    final then = <int>[];
    for (final (row, (title, speaker)) in _classes.indexed) {
      var inTitle = 0;
      var all = true;
      for (final w in words) {
        if (title.contains(w)) {
          inTitle++;
        } else if (!speaker.contains(w)) {
          all = false;
          break;
        }
      }
      if (!all || inTitle == 0) continue;
      (inTitle == words.length ? first : then).add(row);
    }
    return [...first, ...then];
  }

  /// Each as [plainText] has the beginning of a word.
  static List<String> _words(String text) => [
    for (final w in plainText(text).split(' '))
      if (w.isNotEmpty) ' $w',
  ];
}

class _Page {
  _Page(this.target, this.name, this.count) : plain = _plainName(name);

  final UserTarget target;
  final Bilingual name;
  final int count;
  final String plain;
}

String _plainName(Bilingual name) =>
    '${plainText(name.en ?? '')}${plainText(name.he ?? '')}';

/// Vowels and their like, quotes, geresh and gershayim.
bool _isMark(int c) =>
    (c >= 0x591 && c <= 0x5bd) ||
    (c >= 0x5bf && c <= 0x5c7) ||
    const {
      0x22, 0x27, 0x5f3, 0x5f4, 0x2018, 0x2019, 0x201c, 0x201d, //
    }.contains(c);

final _letterOrNumber = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Of the characters met so far that are neither ASCII nor alef to tav.
final _others = <int, bool>{};

bool _isInWord(int c) =>
    (c >= 0x5d0 && c <= 0x5ea) || // א to ת
    (c >= 0x61 && c <= 0x7a) || // a to z
    (c >= 0x30 && c <= 0x39) || // 0 to 9
    (c > 0x7f &&
        (_others[c] ??= _letterOrNumber.hasMatch(String.fromCharCode(c))));

/// [text] in small letters, without vowels, gershayim or punctuation, a space
/// before each word.
///
/// A letter at a time: the first search does this to every title there is, and
/// regular expressions over all of them held up the screen.
String plainText(String text) {
  final plain = StringBuffer();
  var between = true;
  for (final c in text.toLowerCase().runes) {
    if (_isInWord(c)) {
      if (between) plain.write(' ');
      between = false;
      plain.writeCharCode(c);
    } else if (!_isMark(c)) {
      between = true;
    }
  }
  return plain.toString();
}
