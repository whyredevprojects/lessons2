# CLAUDE.md — packages/text_sections

The text shell's layout for a book with section structure: labelled,
nested, numbered sections (Shaar HaYichud's text). An extension of
[`text_shell`](../text_shell/CLAUDE.md) through its seam
(`package:text_shell/text_shell_plugin.dart`), and the reference for how a
layout package is built. Only an app whose book has sections depends on it.

## Boundaries

- **Builds only on the seam.** It imports `text_shell.dart` and
  `text_shell_plugin.dart`, never `text_shell/src/`. If it needs something
  the seam lacks, widen the seam deliberately (in text_shell's docs), don't
  reach into the core.
- **The section rules are the site's.** `flattenChapter` numbers every
  sibling section (labelled or not), lists a section when it has lines of
  its own or a label, and skips empty ones while still counting them, so
  the reader's numbers, the contents' and the website's agree. Its line
  order must stay the core's (`chapterParagraphs`, the format's own walk);
  a test checks it.
- **The text goes through the core's lines.** `SectionedTextLayout` draws
  headings, numbers and indents around `ReaderTextScope.line`, never its own
  line widget, so follow-along, playing and scrolling behave as in every
  app. With headings hidden it renders the core's `ParagraphText`, labels
  kept for screen readers.
- **Rendering is synchronous.** The layout builds every line in the frame
  it is built (the reader opens at a line and follows along right after
  layout), so it flattens the chapter it is given rather than waiting on a
  provider.
- **The headings option** ("Section headings") is offered when the book has
  labels, decided book-wide so it doesn't come and go between chapters, and
  always while they are hidden, so hiding can be undone. An app declares
  whether its book has labels (`hasLabels`); left out, the book is scanned
  until a chapter has one, which for a book with none loads every chapter.
- **Its preference keeps its old key.** `showSectionHeadings` was a core
  setting before this package existed; the key is on users' devices, so it
  stays bare (the one exception to the `<id>.<name>` rule). Never change it.
- **The contents** list labelled sections only, numbered as in the reader,
  whatever the headings preference (hiding headings is a reading
  preference).

## Code generation

Riverpod generator (`*.g.dart`): `melos run build_runner`.
