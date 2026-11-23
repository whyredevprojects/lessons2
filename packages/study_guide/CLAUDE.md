# CLAUDE.md — packages/study_guide

The study guide view: a class series' study guide of the chapter (its
translation phrase by phrase and the class's teaching, block by block)
beside the text, synced to the playing class. A `ReaderPlugin` of
[`text_shell`](../text_shell/CLAUDE.md), built only on its seam
(`text_shell.dart`, `text_shell_plugin.dart`; never `src/`). The design
is [docs/study-guide-view.md](../../docs/study-guide-view.md); read it
before changing behaviour.

## Boundaries

- **Every build has it; the edition is gated.** An app always registers
  `StudyGuidePlugin`. Its `PublishedStudySource` reads one
  `StudyEdition`: `public` (the default) everywhere, or `beta` only under
  `if (studyBetaEnabled)` from [`feature_flags`](../feature_flags/CLAUDE.md),
  so the beta's code and folder name are removed from every other build.
  Nothing here reads a flag. The closed beta and branch previews read the
  beta; production web, store releases and local release builds never do.
  A beta build may name another site for the data
  (`PublishedStudySource.siteUrls`, from feature_flags' `studyDataBase`).
  `tool/ci/verify_gate.sh` looks for the beta folder's name
  (`StudyEdition.beta`, keep it a string literal there) beside
  feature_flags' marker, and for the plugin's own marker
  (`studyGuideCodeMarker`) in every build: keep it reached from the
  plugin's build path.
- **The data is the sections repo's two exports** (spec §6), never its
  pub.dev packages: the public edition, `/data/v1/study/` (the series whose
  teacher allowed publication, sensitive blocks replaced or dropped;
  `chapters` listed with a `path`), and the unlisted beta export,
  `/data/study-beta/` (every series as written; `chapters` by key with a
  `file`). The chapter files have the same shape. The models here are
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
  block none, the first in document order wins an overlap), which phrases
  it is saying and where a section starts in the classes
  (`audio_anchors.dart`), the guide flattened into list items, and the
  contents' rows and which one is current (`guide_contents.dart`).
  Widgets and the pane must use them, not re-derive them.
- **What it takes from the host** (spec §8) is text_shell's public seam
  only (`text_shell.dart`, `text_shell_plugin.dart`): its providers for
  what it reads, app_core's player, and `ReaderScope` for everything it
  does to the reader (plays, reveals, notes, reflows), so the shell's
  rules stay the shell's. Colours and the book's face come from the
  shell's `ReaderColors` (whose palette picks `StudyColors`' set; the app
  registers no theme extension) and `hebrewStyle`. If it needs more, widen
  the seam generically in text_shell, not with study-guide code there.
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
  the split, blocks, phrases, the contents) take data and callbacks; the
  plugin's bindings (`lib/src/plugin/`) bind them to the providers
  (`lib/src/providers/`) and the reader's scope.

## Testing

Pure unit tests for the models, the inline Markdown, the timeline, the
flattening, the contents, the choice and the source; provider tests on
`text_shell_testing`'s container; widget tests of the pure widgets
(`study_widgets_test.dart`) and of the view in the real reader
(`study_guide_view_test.dart`, `text_shell_testing`'s harness). The fixtures are the sections repo's
real exports (its `data/dist/study-beta/`): the beta index as it is, the
public index (`data/dist/v1/study/index.json`) as it is, and
markel-advanced's chapter 9 trimmed by `tool/trim_fixture.dart`. The export
is the source of truth for the shapes: when it changes, rebuild the
fixtures with that tool rather than editing them by hand.

No code generation: plain Riverpod providers.
