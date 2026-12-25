import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:text_library/text_library.dart';

/// The bundled sefarim's contents, as the text library's.
TextLibrary sefarimLibrary(List<ArchiveBook> books) => TextLibrary([
  for (final b in books)
    // A sefer that is all in one part opens at what is in it.
    if (b.nodes case [final only])
      ContentsNode(
        id: b.id,
        name: b.name.text,
        otherName: _other(b.name),
        nodes: [for (final n in only.nodes) _node(n)],
        chapters: _chapters(only),
      )
    else
      ContentsNode(
        id: b.id,
        name: b.name.text,
        otherName: _other(b.name),
        nodes: [for (final n in b.nodes) _node(n)],
      ),
]);

ContentsNode _node(BookNode n) => ContentsNode(
  id: n.id,
  name: n.name.text,
  otherName: _other(n.name),
  nodes: [for (final c in n.nodes) _node(c)],
  chapters: _chapters(n),
);

List<ContentsChapter> _chapters(BookNode n) => [
  for (final c in n.chapters)
    ContentsChapter(
      key: c.id,
      name: c.name.text,
      otherName: _other(c.name),
      number: c.number,
    ),
];

String? _other(Bilingual name) => name.en == null ? null : name.he;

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
