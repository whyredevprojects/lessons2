# CLAUDE.md — packages/text_shell

The text-library shell. A book's text is the main screen; classes attach to
its lines (a line's play button plays or continues from it, follow along
while a class plays); the lecture library (`app_shell`'s pages) is a secondary Classes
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
  plays, each line is brought wholly into view as it becomes current,
  catching up when the chapter opens and when loading ends. Between two
  lines only the bounds are known, so a reader who scrolls is left alone
  while anything from the current line through the next is in view
  (`followRange`); scrolled away from all of that (or opened at another
  line), the text catches up once the quiet window is over.
  Where an app's data has the words read (`chapterWordsProvider`; none by
  default), they are marked in the line and are the bounds instead, so a
  line taller than the screen is followed through.
- **What a reader chooses is a shiur, not a recording** (the owner's
  decision): one teacher's one time through the text, which in the data is a
  series (`Shiur`; an app maps its own data onto that). The recordings of it
  on a chapter are its parts. The picker lists shiurim only, under their
  teachers (`seriesLabelProvider` names them); the parts have a list of their
  own, with the downloads. Choosing a shiur starts nothing, but it takes the
  place of one that is playing, at the same line where it reads it.
- **Start and Continue** (`shiurStart`): one button plays the chosen shiur on
  this chapter, from the part heard last, else from its first part. It goes
  away while a part plays: the player has the controls then. It never means
  the line in view; that is the line's own play button.
- **The chosen class** is the one loaded in the player. It plays every line it
  reads; for other lines its shiur's other parts come next, then the
  teacher's other shiurim, then anyone's (the rest is the site's rule, from
  `shaar_hayichud_data`). A line that plays another shiur is marked and gets a
  note naming it. With follow along on, choosing a class scrolls the text to
  where it is (where it resumes, else its first line), playing or not.
- **The shiur is kept from chapter to chapter**: where it isn't on a chapter,
  another of the same teacher's is, else the first the data gives. An app
  whose series are in no order of preference puts the fullest first.
- **Deliberately small.** The core is the text, the classes on its lines,
  playing from a line and following along. Class topics are a property of
  a class, not the book, so they live in the white-label player (app_core's
  optional topics source), not here. Weigh any addition against the
  complexity it brings; what varies between apps goes in an extension
  package (below), not in the core.
- **Per-app reading features are extensions, never core code.** How the
  text is arranged varies between apps, so it is pluggable through one seam,
  `lib/text_shell_plugin.dart`; an app passes its extensions to
  `textShellOverrides`, and the core knows nothing of any of them. Extension
  packages import only that library and `text_shell.dart`, never `src/`.
  - **One `TextLayout` per app** arranges a chapter's text and gives the
    contents their entries (as data; the home draws them). The core's own
    is plain paragraphs: no headings, numbers or indents. Section structure
    (Shaar HaYichud's labelled, nested sections and the headings option) is
    [`text_sections`](../text_sections/CLAUDE.md)'s layout; an app declares
    there whether its book has labels, so a book without any is never
    scanned for them. Layouts for other books (a commentary beside the main
    text, say) are packages of their own, used only by the app that wants
    them; one can delegate to the sections layout inside its own package.
    The layout also sets how wide the text column grows (`maxTextWidth`: a
    760px reading column by default, null for the full width), so a layout
    that puts columns beside the text can take the room it needs.
  - **`ReaderPlugin`s, in the app's order,** add things beside the text by
    wrapping the reader's body under the toolbar (`wrapBody`). Companion
    panes, such as a study guide synced to the class, live in plugin
    packages, never in the core; they bring their own scroller, data
    sources (provider overrides; `PublishedTextSource.read` reads their own
    published files) and follow-along, from the exported follow providers.
    What they do to the reader goes through `ReaderScope`'s actions
    (reveal a line, play a line or a class from a moment, a note), so the
    shell's rules (the chosen class, the intro offer, the quiet window)
    stay its own; what they hear of it (the followed lines, each play the
    reader asks for, each line tapped, the line it opened at, and what is
    in view with why the text last moved) comes through it too. A pane
    kept in step with the text acts only on the reader's own scrolls:
    every move the core makes (follow along, reveals, keeping its place,
    opening at a line, a plugin's) is tagged with its cause where it
    starts, and any other scroll is the reader's. The same seam lets a
    plugin align the text to a line (unmarked, no quiet window) and hold
    follow along while its pane leads; the core lets go of that hold by
    itself on any play and when the reader scrolls the followed line back
    into view, and without a plugin holding it follow along is unchanged. **Only the play button plays.** A tap on a line's words
    plays nothing and doesn't move the text; it only tells the plugins
    which line the reader pointed at (the study guide shows its place).
  - **Both add their own reading options** (rows after the core's size and
    look: the layout's, then each plugin's) **and own their preferences**
    (`TextPref`, below). Per-track or per-app gating is the app's choice of
    which extensions it passes; there is no feature-flag mechanism.
  - **Fixed in the core, on purpose:** the line cell (its play button, the
    follow-along and marked highlight, the tap on its words: a layout places lines
    through `ReaderTextScope.line` but cannot redraw them, so follow along
    behaves alike in every app), the single scroll view holding every line
    of the text with its `LineScroller` (a layout puts every line in it; a
    plugin's pane brings its own scroller), the reading order (the format's
    own walk, `chapterParagraphs`), the page (its chapter heading and margins;
    only the column's width is the layout's), route, tabs, toolbar and the
    size and look rows, and the core settings. Not built until a real
    consumer needs one: stacking or merging layouts, per-line decorators,
    option grouping or ordering APIs, a hook for another reading order, a
    settings migration framework. Add each deliberately when it is needed,
    not speculatively.
- **Intros.** Many classes talk before reading their first line, and a class
  that reads two chapters hands over to the second. A tap on a class's first
  line on a chapter follows `playStart` (from `shaar_hayichud_data`, the
  site's rule): a short lead-in is played; a longer one plays the line and
  offers the earlier start as a small "From start of class" button attached
  to the player (the site's button and rules: it goes when taken, on the
  next tap, in another class, or once playback reaches the class's next
  line, never sooner than a short floor after the tapped one; nothing else
  times it out). The offer is shell state, not the reader's, so it shows
  on every page with the mini player. Every other line plays from itself.
  Because that offer is easy to miss, the line cell itself also shows the
  start, above the first line of each class of the teacher in effect that
  `playStart` would offer one for (`readerClassStarts`); it plays like a
  plugin's play at a moment. Which classes get it and where it starts are
  `playStart`'s rule, never re-derived here. The follow-along is unchanged:
  the first line stays current through the intro. A plugin's pane that
  starts a class elsewhere than its first line (a study guide's first
  block) gets the same rule through the seam: it says a play is the first
  of the class it shows (`ReaderScope.playAt`'s `first`) and the shell
  snaps or offers; `classStartAt` and `ClassStartRow` give it the row.
- **A class that reads more than one chapter is chosen into this one.** From
  the class picker it starts (or, already loaded, moves) at its part on the
  chapter the text is open at, unless it stands in that chapter already; its
  very start is the same "From start of class" offer. An app whose data says
  what such a class is on tells the picker (`classPartsProvider`): in words
  from when it is here, and which classes are on the chapter beside this one,
  listed last under a heading. A class that only refers to a chapter is not
  one on it: the data leaves it out (the owner's decision).
- **Downloads from the text.** The class picker opens a sheet listing the
  teacher's classes on the chapter, each with its download button, and a
  bar downloading them all when there are two or more. The Downloads page
  is app_shell's, reached from the app bar on every page. The scaffold keeps
  app_core's automatic downloads running; their look-ahead uses this shell's
  "next" (so it stops at the chapter's end, like autoplay).
- **Only aligned classes take part in the text.** There is no UI for classes
  without a published alignment beyond the Classes tab.
- **Autoplay next stays within one chapter** (the site's rule): the chapter
  where the finished class's audio ends, so a class that reads on into the
  next chapter goes on there even though it was followed in the first. This
  shell overrides app_core's `nextLectureResolverProvider` to do it.
- **Which chapter a class is followed in** is one rule, `chapterFor` (the
  followed chapter when the class reads it, else its first); the
  follow-along uses it.
- **Text preferences live in the shell's own Hive box** (`text_settings`,
  plain values, no adapters), never in app_core's shared `AppSettings`:
  the core's (`TextSettings`: text size, follow along, the teacher, the
  last place read; and the chapters read lately, `ReadingHistory`) and,
  beside them, each extension's own `TextPref`s,
  under keys `<extension id>.<name>`. Keys are on users' devices: never
  change one (read a renamed key as a fallback in its owner's code).
  The one bare extension key is `showSectionHeadings`, which was a core
  setting before text_sections existed. `textShellOverrides` asserts that
  no two extensions, nor an extension and the core, share a key. The app's
  look is app-wide, not a text feature, so it is app_core's
  (`AppearanceMode`). Network copies of the book's files are cached in
  `text_cache`.
- **Reading options and the look.** Text size, the app's look and the
  extensions' rows are changed together from the reader's toolbar and
  apply at once to the page behind (a sheet on a phone, a popover on a wide
  screen).
  One look for the whole app, never a separate one for the text. The shell
  owns the palettes and the reader's own colours (`ReaderColors`, a theme
  extension); reader colours come from there, never literals, so every
  palette gets them. An extension with colours of its own picks them by
  the palette `ReaderColors` names. No Settings page yet; add one when there is more than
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
- **An extension can have a row in the app's Settings** (`settings`), beside
  its rows in the reading options: only for what a reader would otherwise not
  find. app_shell's page shows them in a section of their own.
- **A plugin can end a chapter and act on the contents** (`chapterFoot`,
  `contentsActions`): something over the links to the chapters beside it, and
  buttons for the whole contents or for chapters picked from them. A text of
  several books offers the same on each part (`ContentsActions`). The tabs
  are one list (`textTabsProvider`), with the app's own from
  `LibraryConfig.tabs`.
- **Recents of the text** (`TextResumeCards`): the home continues the last
  chapter read and the last class listened to, and "More" beside each lists
  the latest. What was read is this shell's own history; what was listened to
  is app_core's recents, those that read the text, each in the one chapter
  it stopped in. The same cards go on the page of a part of the text, about
  that part only. A class left in the middle is offered
  before one that was finished.
- **An app can put one thing of its own over the home** (`homeNotice`): news
  for its readers, not a feature of the text.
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
  third. Both are fetched from Google Fonts at runtime (`google_fonts`),
  unless the app bundles them (`useBundledFontsOnly`), so their licenses ship in `licenses/` and are registered by
  `textShellOverrides`. The website should use the same text face.
- Same layering as the rest of the workspace: pure widgets take data and
  callbacks; pages bind them to providers. What the reader shows (the
  teacher, the chosen class, which lines are marked, where the chosen class
  stands) is derived in providers (`reader_providers.dart`) from the
  settings, the player and the chapter's alignments; the page only watches
  them and turns taps and changes into actions (play, scroll).

## The book in another shell

An app on the lecture shell can show the text its classes learn: it makes
`bookRoute` (the contents, with the reader under them) one of its tabs and
passes `textReaderOverrides` instead of `textShellOverrides`, which leaves
autoplay to its own shell. Reader plugins work there as here. Chapter names
and their marks in the contents are the app's (`chapterNameProvider`,
`chapterMarkProvider`), and so are the words for picking a series of classes
when what tells them apart isn't the teacher (`seriesWordingProvider`), and
whether the class chosen decides the series shown
(`seriesFollowsClassProvider`). The
scaffold's "From start of class" offer isn't
there: an app whose classes are aligned to the text puts `FromStartBar` under
its own mini player.
`apps/emunas` does all this.

With more than one book, `bookRoute` takes another home and further pages
under it, and `siblingChapterKeysProvider` says which chapters the reader's
previous and next go through; `packages/text_library` is built on these.

## Contract with an app

The app overrides app_core's two infrastructure providers plus
`textShellOverrides(...)` (the `TextSource`, a settings store, the title, the
autoplay rule, and its layout and plugins), hands `textRouterProvider` to
`MaterialApp.router`, and maps app_core's `appearanceModeProvider` through
`textShellThemes` for its themes. See `apps/shaar_hayichud/lib/bootstrap.dart`
and `shaar_hayichud_app.dart` beside it.

## Testing

`lib/text_shell_testing.dart` (test-only, like app_core's) has fakes and a
harness that pumps the real reader and home with a given layout and plugins,
for this package's tests and for extension packages'.
`test/plugin_seam_test.dart` is the seam's own test, with a feature the core
knows nothing of.

## Code generation

Riverpod generator (`*.g.dart`): `melos run build_runner`.
