# CLAUDE.md — apps/emunas

The Emunas app: the shiurim of Harav Moshe Wolfson zt"l on the lecture
library shell ([`packages/app_shell`](../../packages/app_shell/CLAUDE.md)),
with the AI-made notes of each class
([`packages/class_notes`](../../packages/class_notes/CLAUDE.md)) on its page,
and the text of the Tanya
([`packages/text_shell`](../../packages/text_shell/CLAUDE.md)'s contents and
reader) as a tab, opened from the classes that learn it too.

## How to refer to him

"The Mashgiach", "Rav Wolfson", "Rabbi Wolfson" or `Harav Moshe Wolfson
zt"l`; in Hebrew letters "המשגיח". Never "the Rav" or "the Rov" as a
stand-in, and never `shlit"a`. This goes for every text in the app.

## What is here, and what is not

- This folder holds what is Emunas's own: mapping the catalog and notes onto
  the core's models, the words for the improved audio, the home header and
  colors. Anything another app could want belongs in a package.
- **The data is the emunas repository's**, which serves it; the app downloads
  it on the first launch and keeps it (`packages/app_data`, README). New data
  needs no release. Fix a title or a note there, never here.
- **`emunas_snapshot` is for the tests only.** As a dependency of the app it
  would put 17 MB back into it.
- **The Tanya is `seforim_offline`'s** (Sefaria's text), and the app's pubspec
  lists the one book it ships. Its license is CC BY-NC: the app stays
  non-commercial, and the credit stays under the text and in About.
- **The search**, a tab ([`packages/class_search`](../../packages/class_search/CLAUDE.md))
  finds names on the device (`emunas_search.dart`), and what is said inside
  the classes through the Analyze site's own search (`moment_search.dart`; the
  emunas repository's `workers/api`), which times the parts of a shiur as one.
  It has no answers written by AI, and says nothing of them.
- Which chapter a class opens comes from the catalog; `tanya_chapters.dart`
  sets only the classes the catalog names none for, or a wrong one.
- **When a class reads each line comes with the data** (the Tanya timings),
  for the classes that read enough of the text. The others are on the chapter
  they open all the same, or on each one the data says they start: counted in the contents, listed in the class picker
  (which says they don't follow along) and played from there.
  The reader gets every language's classes, a series each
  (`tanya_alignments.dart`), so its series picker chooses the language and
  the text never depends on the filter of the classes' languages, which only
  sets the language it starts with. A line only another language reads is marked.

- **The Tanya's study guide is the classes' write-ups**
  ([`packages/study_guide`](../../packages/study_guide/CLAUDE.md), filled by
  `tanya_study_guide.dart`): arranged by chapter, with the timings saying
  which lines each part goes with and where a class moves to the next
  chapter. There is no translation of the text to show. It is read in the
  language picked for the same classes' notes.
- **The catalog has a tree for each language; the app shows one.** The content
  source merges the trees of the languages shown (`packages/app_shell`'s
  filter): a folder of both is one, a series of both stays two. Folders are
  named in the interface's language, classes in their own.

## Invariants

- **Ids are saved on devices** (favorites, positions, downloads, the
  languages shown, the improved audio's version id, the Tanya's chapter keys): the
  catalog's are used as they are, and none may be renamed after a release.
- **Titles must be distinct**: many repeat in the catalog, and favorites and
  recents show a title alone. `class_labels.dart` tells them apart, and
  `test/bundled_catalog_test.dart` checks the whole catalog.
- **Hebrew-script text carries its own direction** (`packages/l10n`'s
  marks), and so does English that a right-to-left screen could reorder.
- **Everything generated is shown with the catalog's AI label.** The series
  descriptions and one-liners in the catalog are generated too; they are left
  out where there is no room for the label.
- **No cross-origin isolation headers on the web** (`web/_headers` in
  shaar_hayichud): media.emunas.com doesn't send
  `Cross-Origin-Resource-Policy`, so with them the browser blocks the audio.
