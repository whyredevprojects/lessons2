# CLAUDE.md — packages/text_library

Several books over `text_shell`'s reader: the contents, their pages and their
route. It knows no app's data and no book by name.

## Boundaries and invariants

- **The reader stays text_shell's.** This package gives it the names of
  chapters, their siblings and a home, through `bookRoute` and the providers
  text_shell offers for that; it imports `text_shell.dart` and nothing under
  `src/`. A need of the reader is a seam there, not a copy here.
- **One chapter key space for all books.** Keys must be unique over the whole
  library, and so must the ids of parts; `TextLibrary` refuses duplicates.
  Both are in addresses, and chapter keys are saved on devices as the place
  the reader left off: never renamed after a release.
- **The contents are known without opening a chapter**, so they must be cheap:
  an app with thousands of chapters builds them from an index, not the texts.
- **What classes there are, and which count, is the app's** (`classCount`).
  A language filter or any other choice goes in there.
- **Each book's and part's page continues what was read and listened to in
  it**, with text_shell's `TextResumeCards` over the chapters under it.
- **Plugins' actions on chapters** work on every part and on what is picked
  from its page, a part standing for the chapters under it.
- Names are shown as given. A name in the other script is set apart by
  direction here, whichever way the interface runs. The library may watch the
  interface's language, to give them in it.

## Testing

`test/text_library_test.dart` goes through the pages on the real reader, with
the fakes of `text_shell_testing.dart`; `test/resume_test.dart` does the same
for the cards that continue, and `test/picking_test.dart` for picking.
