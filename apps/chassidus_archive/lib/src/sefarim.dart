import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:l10n/l10n.dart';
import 'package:text_library/text_library.dart';

import 'archive_content.dart' show NameIn;

/// The bundled sefarim's contents, as the text library's, named in the
/// interface's language.
TextLibrary sefarimLibrary(List<ArchiveBook> books, AppLocalizations words) =>
    TextLibrary([
      for (final b in books)
        // A sefer that is all in one part opens at what is in it.
        if (b.nodes case [final only])
          ContentsNode(
            id: b.id,
            name: b.name.of(words),
            otherName: _other(b.name, words),
            nodes: [for (final n in only.nodes) _node(n, words)],
            chapters: _chapters(only, words),
          )
        else
          ContentsNode(
            id: b.id,
            name: b.name.of(words),
            otherName: _other(b.name, words),
            nodes: [for (final n in b.nodes) _node(n, words)],
          ),
    ]);

ContentsNode _node(BookNode n, AppLocalizations words) => ContentsNode(
  id: n.id,
  name: n.name.of(words),
  otherName: _other(n.name, words),
  nodes: [for (final c in n.nodes) _node(c, words)],
  chapters: _chapters(n, words),
);

List<ContentsChapter> _chapters(BookNode n, AppLocalizations words) => [
  for (final c in n.chapters)
    ContentsChapter(
      key: c.id,
      name: c.name.of(words),
      otherName: _other(c.name, words),
      number: c.number,
    ),
];

/// The Hebrew under an English name.
String? _other(Bilingual name, AppLocalizations words) =>
    words.isHebrew || name.en == null ? null : name.he;

/// Every chapter of [books], by its id.
Map<String, BookChapter> chaptersOf(List<ArchiveBook> books) {
  final all = <String, BookChapter>{};
  void visit(BookNode n) {
    n.nodes.forEach(visit);
    for (final c in n.chapters) {
      all[c.id] = c;
    }
  }

  for (final b in books) {
    b.nodes.forEach(visit);
  }
  return all;
}

/// The line that a sefer's licenses ask for.
String creditOf(ArchiveBook book) => [
  for (final c in book.credits)
    if (c.copyright.contains(c.edition.text))
      '${c.copyright} (${c.license})'
    else
      '${c.edition.text}, ${c.copyright} (${c.license})',
].join('; ');
