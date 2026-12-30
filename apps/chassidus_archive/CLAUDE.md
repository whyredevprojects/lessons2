# CLAUDE.md — apps/chassidus_archive

The Chassidus archive on the lecture library shell
([`packages/app_shell`](../../packages/app_shell/CLAUDE.md)), with the AI-made
notes on a class's page
([`packages/class_notes`](../../packages/class_notes/CLAUDE.md)) and the
seforim as a tab ([`packages/text_library`](../../packages/text_library/CLAUDE.md)),
with study guides beside them
([`packages/study_guide`](../../packages/study_guide/CLAUDE.md)).
The way through it follows the archive's plain site, not its mini-sites.

## What is here, and what is not

- This folder holds what is the archive's own: the tree of pages
  and mapping the data onto the packages' models. Anything
  another app could want belongs in a package.
- **The data is the chassidus-archive repository's**, downloaded and kept by
  `packages/app_data` (README). Nothing else is fetched but the audio, and
  nothing is sent but what is typed in the search or asked of the AI, to the
  archive's own server (`archive_search.dart`), and what someone who signs in
  saves (`packages/account`): the privacy
  policy and the store's forms (`store/play-answers.md`) say so. Fix a title, a speaker or a timing there,
  never here, and don't work a fact out of a title: a field that is missing
  is added to the data.
- **The language filter is `packages/app_shell`'s**, the same as Emunas's; the
  lists, the reader and its study guides are given what it hides. Names
  (folders, speakers, sefarim) are in the interface's language, which is
  another setting.

## The tree of pages

`archive_tree.dart` works out what is on a page from its id (`scope.dart`):
where it is and what narrows it. Its rules, which
`test/bundled_archive_test.dart` checks on all the data:

- Every class can be reached, and from its speaker too.
- A page is never empty and never too long to look through; one that would be
  splits by what its classes really differ in.
- A folder's count is exactly what opens from it.
- **What a teacher taught again and again is listed by round** (the data's
  field: a number and years) where his classes on a chapter or maamar are many
  or a source's series mixes rounds. A short list stays a list: the names
  tell the rounds apart.
- **The Rebbe is first and apart**, never listed, ranked or counted with the
  speakers. The data says who that is.

## The reader's shiurim

`sefarim_text.dart` makes them of the data's speaker and round: a teacher who
taught a sefer ten times has ten, and one with no round has one. A shiur's id
is saved on devices with the speaker's, which stands for it on a chapter where
that round isn't.

## The study guides

The data has its own for Shaar HaYichud (`BookChapter.guidesPack`), one of each
teacher, with a translation phrase by phrase. For every other sefer
`archive_study_guide.dart` makes them from the notes of the classes that learn a
chapter. Which lines a class reads, and when, are fields of the data.

- **The data's guides come first**, and its classes get no other: their notes are
  taken from the guide. They are in English only.
- **The view is off until the reader turns it on** (the owner's decision).
- **A reader sees one without knowing whom to pick**: with the view on, a
  chapter the teacher picked has none of shows another's, named in its header.
  The class in the player always comes first, and never gets another teacher's
  guide.
- **A guide is one way through the chapter.** Classes are put together by
  series, but not the many years of one that is taught over and over.
- **Which teacher's classes the lines play has nothing to do with it.**
- A chapter's guides are found when it opens: finding them all would mean
  reading every sefer and all the notes.
- Notes lack things a guide can have (answers to the questions, takeaways):
  leave them out, never fill them in.

## Invariants

- **Ids are saved on devices** (favorites, positions, downloads, chapter
  keys, the languages): the data's are used as they are, and the forms in
  `scope.dart` may not change after a release.
- **What is opened by itself opens in any language**: a favorite, a link or
  the class playing is never hidden by the filter. A class with no language
  always shows.
- **A class has many ways to it.** Its trail and autoplay go by the page it
  was last listed on (`PagesSeen`), so they follow how the listener came.
- **Hebrew-script text carries its own direction** (`packages/l10n`'s marks).
- **The notes are shown with the notice that AI wrote them.**
- **A class links to its page at its source only when the data gives one.**
  Otzer HaChassidus's classes have none on purpose: the archive's data leaves
  out links to that site, so never build one here.
- **New data reaches installed apps by itself**, without a release: what the
  code takes for granted about the data is checked there, before it is served.
- **On the web, nothing comes from Google's hosts** and little is downloaded
  before it is needed (README, "On the web").
- **The texts' licenses are credited in About, from the data.** Most are
  non-commercial, and so the app has to be.
