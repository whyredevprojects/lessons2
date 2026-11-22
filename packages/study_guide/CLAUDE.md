# CLAUDE.md — packages/study_guide

The study guide view: a class series' study guide of the chapter (its
translation phrase by phrase and the class's teaching, block by block)
beside the text, synced to the playing class. A `ReaderPlugin` of
[`text_shell`](../text_shell/CLAUDE.md), built only on its seam
(`text_shell.dart`, `text_shell_plugin.dart`; never `src/`). The design
is [docs/study-guide-view.md](../../docs/study-guide-view.md); read it
before changing behaviour.

## Boundaries

- **Closed beta only.** An app registers `StudyGuidePlugin` (and builds
  its `PublishedStudySource`) only under `if (studyGuideEnabled)` from
  [`feature_flags`](../feature_flags/CLAUDE.md), so the code is removed
  from every other build. Nothing here reads a flag. Production, branch
  previews and local release builds never have it (the gate is the
  feature_flags one as implemented, not the spec's D11).
- **The data is the sections repo's unlisted export**, `/data/study-beta/`
  on the site (an index and one file per series and chapter; spec §6),
  never the public pub.dev packages or `/data/v1/`. The models here are
  hand-written and lenient: unknown keys ignored, an entry missing what it
  needs left out, a wrong type read as absent, and only a schema version
  other than 1 (or a file that isn't an object) refused. A file that can't
  be read is "no guide", never an error.
- **No mid-view swaps.** The cached copy is read first and refreshed in the
  background once per run; the refreshed copy is what the next opening of
  a guide gets. The index is read once per run. Its own Hive box
  (`study_cache`), plain strings.
- **Its preferences are `TextPref`s** in the shell's settings store, keys
  `studyGuide.<name>` (on users' devices: never change one).
- **The now-playing rules are pure and tested** (`lib/src/logic/`): which
  guide a chapter shows (the playing class's series, else the reader's
  teacher's, never a teacher's guide over another teacher's playing class),
  which block a class is on (the reader's follow-along rules: the intro
  holds the first block, a gap holds the last one started, past the last
  block none, the first in document order wins an overlap) and the guide
  flattened into list items. Widgets and the pane must use them, not
  re-derive them.
- **What it takes from the host** (spec §8) is the seam's: the chapter
  (`chapterProvider`), the followed lines (`ReaderScope.current`, already
  gated by Follow along), the reader's plays (`ReaderScope.plays`: guide
  follow resumes on each) and the line it opened at (`openedAt`), the
  settings (`textSettingsProvider`: follow along, the text size), the
  teacher (`readerTeacherProvider`) and the chosen class
  (`readerClassChoiceProvider`), app_core's `playbackProvider`, and
  `ReaderScope`'s actions: `playAt` (a block's play button), `revealLine`
  (a phrase or incipit tap), `note`, `reflow` (every change of layout or
  split). Chapters open through `TextRoutes`. Colours and the book's face
  come from the shell's `ReaderColors` (its palette picks `StudyColors`'
  set, so the app registers no theme extension) and `hebrewStyle`. If it
  needs more, widen the seam generically in text_shell, not with
  study-guide code there.
- **The text pane is the host's, untouched.** `wrapBody` places it once in
  every layout (stacked, side by side, guide alone with the text
  offstage) so it stays mounted, and only through `reflow`, so it keeps
  its place. Its follow-along (and quiet window) are the host's; the
  guide's own follow is the pane's and never moves the text.
- **Amber means now playing**, nothing else: the guide's tints
  (`StudyColors`) stay apart from `ReaderColors.followFill`/`followBar`.
- **The guide's list is `scrollable_positioned_list`**, the spec's
  fallback (§5): the spike found `super_sliver_list` springing back after
  a jump to a far item whose offset was still estimated, while this one
  lays out from the item it is sent to, so following lands exactly.
- **Layering as elsewhere:** pure widgets (`lib/src/widgets/`: the pane,
  the split, blocks, phrases) take data and callbacks; the plugin's
  bindings (`lib/src/plugin/`) bind them to the providers
  (`lib/src/providers/`) and the reader's scope.

## Testing

Pure unit tests for the models, the inline Markdown, the timeline, the
flattening, the choice and the source; provider tests on
`text_shell_testing`'s container; widget tests of the pure widgets
(`study_widgets_test.dart`) and of the view in the real reader
(`study_guide_view_test.dart`, `text_shell_testing`'s harness). The fixtures are the sections repo's
real export (its `data/dist/study-beta/`): the index as it is, and
markel-advanced's chapter 9 trimmed by `tool/trim_fixture.dart`. The export
is the source of truth for the shapes: when it changes, rebuild the
fixtures with that tool rather than editing them by hand.

No code generation: plain Riverpod providers.
