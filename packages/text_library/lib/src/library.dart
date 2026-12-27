/// The books of an app, in the order it lists them. It has their contents
/// only; the words are read from the app's `TextSource` when a chapter opens.
final class TextLibrary {
  TextLibrary(this.books) {
    void visit(ContentsNode node, List<ContentsNode> above) {
      final path = List<ContentsNode>.unmodifiable([...above, node]);
      if (_paths.containsKey(node.id)) {
        throw ArgumentError('Two parts of the library are "${node.id}"');
      }
      _paths[node.id] = path;
      for (final child in node.nodes) {
        visit(child, path);
      }
      for (final chapter in node.chapters) {
        if (_chapters.containsKey(chapter.key)) {
          throw ArgumentError('Two chapters are "${chapter.key}"');
        }
        _chapters[chapter.key] = (chapter: chapter, path: path);
        (_ofBook[path.first.id] ??= []).add(chapter.key);
      }
    }

    for (final book in books) {
      visit(book, const []);
    }
  }

  /// Each book is the top of its own contents.
  final List<ContentsNode> books;

  final _paths = <String, List<ContentsNode>>{};
  final _chapters =
      <String, ({ContentsChapter chapter, List<ContentsNode> path})>{};
  final _ofBook = <String, List<String>>{};

  /// Every chapter's key, book after book: a `TextSource`'s `chapterKeys`.
  late final List<String> chapterKeys = List.unmodifiable(_chapters.keys);

  ContentsChapter? chapter(String key) => _chapters[key]?.chapter;

  /// The book and the parts [chapterKey] is in, outermost first; empty for a
  /// chapter the library doesn't have.
  List<ContentsNode> pathOfChapter(String chapterKey) =>
      _chapters[chapterKey]?.path ?? const [];

  /// The node [id] with those it is in, outermost first; empty for none.
  List<ContentsNode> pathOfNode(String id) => _paths[id] ?? const [];

  /// The chapters of the book [chapterKey] is in, in order.
  List<String> chaptersOfBookOf(String chapterKey) =>
      _ofBook[pathOfChapter(chapterKey).firstOrNull?.id] ?? const [];

  /// A chapter's name where nothing around it says which book it is of. One
  /// that goes by a number has the name of the part it is counted in.
  String fullName(String chapterKey) {
    final found = _chapters[chapterKey];
    if (found == null) return chapterKey;
    final (:chapter, :path) = found;
    return chapter.number == null
        ? chapter.name
        : '${path.last.name} · ${chapter.name}';
  }

  /// The name of the book [chapterKey] is of, unless [fullName] has it.
  String? bookBeside(String chapterKey) {
    final found = _chapters[chapterKey];
    if (found == null) return null;
    final (:chapter, :path) = found;
    return chapter.number != null && path.length == 1 ? null : path.first.name;
  }
}

/// A book, or a part of one: more parts, chapters, or both.
final class ContentsNode {
  const ContentsNode({
    required this.id,
    required this.name,
    this.otherName,
    this.nodes = const [],
    this.chapters = const [],
  });

  /// Unique in the library, and in links: never renamed.
  final String id;
  final String name;

  /// The name in another language, shown under [name].
  final String? otherName;

  final List<ContentsNode> nodes;
  final List<ContentsChapter> chapters;

  /// The keys of its chapters, its parts' included, in order.
  Iterable<String> get chapterKeys => [
    for (final node in nodes) ...node.chapterKeys,
    for (final chapter in chapters) chapter.key,
  ];

  /// How many chapters it has, its parts' included.
  int get chapterCount =>
      nodes.fold(chapters.length, (n, node) => n + node.chapterCount);
}

/// What the reader opens as one page.
final class ContentsChapter {
  const ContentsChapter({
    required this.key,
    required this.name,
    this.otherName,
    this.number,
  });

  /// Its key in the app's `TextSource`, saved as the place read: never
  /// renamed.
  final String key;
  final String name;
  final String? otherName;

  /// Null for one that goes by its name and not a number.
  final int? number;
}
