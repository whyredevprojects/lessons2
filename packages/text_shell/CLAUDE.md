# CLAUDE.md — packages/text_shell

The text-library shell. A book's text is the main screen; classes attach to
its lines (tap a line to play or continue from it, follow along while a class
plays); the lecture library (`app_shell`'s pages) is a secondary Classes
tab. Built on [`app_core`](../app_core/CLAUDE.md) like `app_shell`, and the
reason `app_core` was split out.

## Boundaries

- **The book's format is the shaar-hayichud-sections v1 format**, read through
  that repo's `shaar_hayichud_data` package (models plus the follow-along
  logic ported from the site). There is deliberately no generic text model
  here: a second book publishes the same files. Don't add one until a second
  book needs something the format lacks.
- **The follow-along rules live in `shaar_hayichud_data`**, not here, so the
  app and the website behave alike (shared test vectors there). Use them;
  don't re-derive which class plays or which line is current. One
  deliberate difference: the reader always keeps the class's place in the
  text. During the intro (from the start of the class's part on the
  chapter) its first line is current, and between two of its lines the last
  one read stays current however long the teacher explains (the site shows
  neither). Only after the class's last line on the chapter does the hold
  apply (`followSpans`). Where a class is opened at (`classLineAt`) follows
  the same rule, so the highlight and the scroll target can't diverge.
- **Follow along follows the class in the player**, however it was started
  (a line, the class picker, the Classes tab, a restored session): while it
  plays, its current line is kept wholly in view, catching up when the
  chapter opens, when loading ends, and once the quiet window after a
  scroll by hand (or an open at another line) is over.
- **The chosen class** is the one loaded in the player (picked with the
  reader's class picker or by playing a line). It plays every line it
  reads; other lines still play, the best other class (the site's rule,
  from `shaar_hayichud_data`). Another class of the same teacher plays
  silently: to the listener it's the same teacher, so only a line that
  plays another teacher is marked and gets a note. With no class chosen,
  lines the teacher has no class on are marked the same way. Picking
  another teacher loads their first class on the chapter when a class of
  another teacher is loaded. With follow along on, choosing a class
  scrolls the text to where it is (where it resumes, else its first line),
  playing or not.
- **Deliberately small.** The core is the text, the classes on its lines,
  playing from a line and following along. No transcript pane: the book
  already is the written view of the class. Class topics are a property of
  a class, not the book, so they live in the white-label player (app_core's
  optional topics source), not here. Weigh any addition against the
  complexity it brings.
- **Section structure is optional.** Labelled, nested, numbered sections are
  a feature of Shaar HaYichud's text, not of books in general: show them when
  a chapter has them, and keep a book that is only chapters of lines fully
  supported (Shaar HaYichud's own later chapters have no labels). Readers
  can hide the headings, and with them the numbers and nesting indents —
  all are the section structure (the contents keep them, screen
  readers still get them); the option is offered only for a book that has
  any, decided book-wide so it doesn't come and go between chapters, and
  always while they are hidden.
  **Before adding a book or app without headings:** "does the book have
  any" is found today by scanning chapters until one has a label. That
  stops at chapter 1 for Shaar HaYichud, but a book with none loads (and
  network-refreshes) every chapter just to learn that. Give that book a
  declared flag first — in its published data/catalog, or per app as a
  shell override — so the headings concept is switched on or off up front
  rather than discovered.
- **Intros.** Many classes talk before reading their first line, and a class
  that reads two chapters hands over to the second. A tap on a class's first
  line on a chapter follows `playStart` (from `shaar_hayichud_data`, the
  site's rule): a short lead-in is played; a longer one plays the line and
  offers the earlier start as a small "From start of class" button attached
  to the player (the site's button and rules: it goes when taken, on the
  next tap, in another class, or once playback is past the line; nothing
  else times it out). The offer is shell state, not the reader's, so it
  shows on every page with the mini player. Every other line plays from
  itself.
- **Downloads from the text.** The class picker opens a sheet listing the
  teacher's classes on the chapter, each with its download button, and a
  bar downloading them all when there are two or more. The Downloads page
  is app_shell's, reached from the app bar on every page. The scaffold keeps
  app_core's automatic downloads running; their look-ahead uses this shell's
  "next" (so it stops at the chapter's end, like autoplay).
- **Only aligned classes take part in the text.** There is no UI for classes
  without a published alignment beyond the Classes tab.
- **Autoplay next stays within the followed chapter** (the site's rule); this
  shell overrides app_core's `nextLectureResolverProvider` to do it.
- **Which chapter a class is in** is one rule, `chapterFor` (the followed
  chapter when the class reads it, else its first); autoplay next and the
  follow-along both use it.
- **Text preferences live in the shell's own Hive box** (`text_settings`,
  plain values, no adapters), never in app_core's shared `AppSettings`:
  text size, whether section headings show, follow along, the teacher, the
  last place read. The app's look is app-wide, not a text feature, so it is
  app_core's (`AppearanceMode`). Network copies of the book's files are
  cached in `text_cache`.
- **Reading options and the look.** Text size, section headings and the
  app's look are changed together from the reader's toolbar and apply at
  once to the page behind (a sheet on a phone, a popover on a wide screen).
  One look for the whole app, never a separate one for the text. The shell
  owns the palettes and the reader's own colours (`ReaderColors`, a theme
  extension); reader colours come from there, never literals, so every
  palette gets them. No Settings page yet; add one when there is more than
  the look to put on it.
- **No search, on purpose.** It is not a priority. If it is ever added, put
  it behind an overridable provider interface (query in, results out): other
  apps would back search with a server or other APIs, so the shell must not
  assume an in-memory index over its own text.
- **Getting back fast.** The app opens on the saved start screen
  (long-press a tab; app_core's `AppSettings.startDestination`), Text by
  default, and Text opens at the last place read. Its scaffold mounts
  app_core's `PlaybackSessionHost`, which restores the last class, paused
  where it stopped, and keeps automatic downloads alive. A saved `home` (the
  lecture shell's default, indistinguishable from "never chose") opens Text.
- The lecture library is mounted unchanged at `/`, because its pages link to
  those paths; the shell's own pages live under their own paths.
- **Navigation follows app_shell's contract** (its CLAUDE.md): push within a
  tab, `go` for jumps between tabs (the Text tab's chapters are nested
  under `/text`, so `go` to a chapter keeps the contents under it, and
  prev/next replaces the chapter), links built with `LibraryPaths` /
  `TextRoutes` (keys encoded), the router from `shellRouter`. The shell's
  home is the text: Back at another tab's root goes to the start tab, and
  the error page and a Downloads page with nothing under it go to the
  text.
- **Two typefaces, split by content** (`lib/src/text/fonts.dart`): the book's
  own words, wherever they appear (reader, outline headings, snippets), in a
  Frank Ruehl serif via `hebrewStyle`; everything the app says in a sans
  that the app puts in its theme with `textShellTextTheme`. Don't add a
  third. Both are fetched from Google Fonts at runtime (`google_fonts`), so
  their licenses ship in `licenses/` and are registered by
  `textShellOverrides`. The website should use the same text face.
- Same layering as the rest of the workspace: pure widgets take data and
  callbacks; pages bind them to providers. What the reader shows (the
  teacher, the chosen class, which lines are marked, where the chosen class
  stands) is derived in providers (`reader_providers.dart`) from the
  settings, the player and the chapter's alignments; the page only watches
  them and turns taps and changes into actions (play, scroll).

## Contract with an app

The app overrides app_core's two infrastructure providers plus
`textShellOverrides(...)` (the `TextSource`, a settings store, the title, the
autoplay rule), hands `textRouterProvider` to `MaterialApp.router`, and maps
app_core's `appearanceModeProvider` through `textShellThemes` for its
themes. See `apps/shaar_hayichud/lib/bootstrap.dart` and
`shaar_hayichud_app.dart` beside it.

## Code generation

Riverpod generator (`*.g.dart`): `melos run build_runner`.
