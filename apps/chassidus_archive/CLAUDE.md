# CLAUDE.md — apps/chassidus_archive

The Chassidus archive on the lecture library shell
([`packages/app_shell`](../../packages/app_shell/CLAUDE.md)), with the AI-made
notes on a class's page
([`packages/class_notes`](../../packages/class_notes/CLAUDE.md)) and the
seforim as a tab ([`packages/text_library`](../../packages/text_library/CLAUDE.md)).
The way through it follows the archive's plain site, not its mini-sites.

## What is here, and what is not

- This folder holds what is the archive's own: the tree of pages, the
  language filter, and mapping the data onto the packages' models. Anything
  another app could want belongs in a package.
- **The data is the chassidus-archive repository's**, in two packages
  (README). Nothing is fetched but the audio, fonts included: the privacy
  policy and the store's forms (`store/play-answers.md`) say so. Fix a title, a speaker or a timing there,
  never here, and don't work a fact out of a title: a field that is missing
  is added to the data.
- **The language filter is `language_filter.dart` and what it is passed to.**
  Nothing in the core knows of it: the button goes in through
  `LibraryConfig.appBarActions`, and the lists and the reader are given the
  languages. To swap it for another way of choosing, replace that file.

## The tree of pages

`archive_tree.dart` works out what is on a page from its id (`scope.dart`):
where it is and what narrows it. Its rules, which
`test/bundled_archive_test.dart` checks on all the data:

- Every class can be reached, and from its speaker too.
- A page is never empty and never too long to look through; one that would be
  splits by what its classes really differ in.
- A folder's count is exactly what opens from it.
- **The Rebbe is first and apart**, never listed, ranked or counted with the
  speakers. The data says who that is.

## Invariants

- **Ids are saved on devices** (favorites, positions, downloads, chapter
  keys, the languages): the data's are used as they are, and the forms in
  `scope.dart` may not change after a release.
- **What is opened by itself opens in any language**: a favorite, a link or
  the class playing is never hidden by the filter. A class with no language
  always shows.
- **A class has many ways to it.** Its trail and autoplay go by the page it
  was last listed on (`PagesSeen`), so they follow how the listener came.
- **Hebrew-script text carries its own direction** (`bidi.dart`).
- **The notes are shown with the notice that AI wrote them**, and every class
  links to its page at its source.
- **The texts' licenses are credited in About, from the data.** Most are
  non-commercial, and so the app has to be.
