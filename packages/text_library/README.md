# text_library

Many books in the reader of `packages/text_shell`: a home that lists them,
and for each its contents, as deep as they go (Rambam, a sefer, its halachos,
a chapter). For any app on the lecture shell that has more than one text.

- A part opens on a page of its own, with the way up on it; a part whose
  chapters are numbered shows them as a grid.
- Each part and chapter can say how many classes there are on it.
- "Continue reading" and following a class work as they do with one book, and
  each book's and part's page has its own.
- The reader's previous and next chapter stay inside a book.

An app builds a `TextLibrary` of its own contents, implements text_shell's
`TextSource` for the words, and adds the route as a tab:

```dart
final library = TextLibrary([
  ContentsNode(id: 'tanya', name: 'Tanya', chapters: [...]),
]);

ProviderScope(overrides: [
  ...textReaderOverrides(source: source, settings: settings),
  ...textLibraryOverrides(library, classCount: ...),
]);

LibraryTab(route: libraryRoute(), ...);
```

`apps/chassidus_archive` does this. See `CLAUDE.md` for the boundaries.
