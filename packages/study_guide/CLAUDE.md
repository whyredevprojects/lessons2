# CLAUDE.md — packages/study_guide

The study guide view: a class series' study guide of the chapter (its
translation phrase by phrase and the class's teaching, block by block)
beside the text, synced to the playing class. A `ReaderPlugin` of
[`text_shell`](../text_shell/CLAUDE.md), built only on its seam
(`text_shell.dart`, `text_shell_plugin.dart`; never `src/`). The design
is [docs/study-guide-view.md](../../docs/study-guide-view.md); read it
before changing behaviour.

## Boundaries

- **Two tiers of series, one source.** `PublishedStudySource` reads the
  sections repo's `/data/v1/study/`: `index.json` (the series whose
  teacher allowed publication) and `index-advanced.json` (the advanced
  series), both in its public edition and v1 shape; a missing advanced
  index is "no advanced series", never an error. The source returns both;
  which series the reader sees is decided in the providers
  (`lib/src/logic/study_tiers.dart`), not the source: the advanced series
  only once unlocked (a hidden unlock in the reading options) and with
  their switch on, so toggling them never refetches.
- **One schema, the published one.** Both indexes and the chapter files
  are read with `shaar_hayichud_data`'s generated models
  (`StudyIndex`, `StudyGuide`), never models of this package's own;
  `lib/src/model/study_model.dart` only adds what the app derives from
  them (the flattened blocks, a block's main audio, parsed prose, a
  chapter's guides). The models are strict: a file that doesn't match the
  schema the package was generated from is a `FormatException`, read as
  "no guide", until the app upgrades the package. A file that can't be read
  is "no guide", never an error.
- **An app can fill the guides itself** with a `StudySource` of its own over
  the same models (`apps/emunas` makes them from its classes' notes). What
  such guides lack is said once, to `StudyGuidePlugin` (no translation),
  and a chapter none of the text's classes read takes its guide from the
  series the app names. A guide can be in Hebrew letters: its own prose takes
  its direction from its text (`guideTextDirection`), and chapters go by
  the host's names.
- **A library of many books gives its index a chapter at a time**
  (`LibraryStudySource`; `apps/chassidus_archive`), so nothing here may count
  on knowing every guide there is, on chapters that go by number, or on all
  chapters being one book's. Such a source can also give a notice to show
  above a guide.
- **What only some apps want is off unless `StudyGuidePlugin` is told**: any
  teacher's guide where the reader's teacher has none, say.
- **No mid-view swaps.** The cached copy is read first and refreshed in the
  background once per run; the refreshed copy is what the next opening of
  a guide gets. The indexes are read once per run. Its own Hive box
  (`study_cache`), plain strings, keyed by the path on the site.
- **Its preferences are `TextPref`s** in the shell's settings store, keys
  `studyGuide.<name>` (on users' devices: never change one).
- **Ships no assets** and is used by the app alone: its content comes
  from the network.
- **The view's switch is in the reading options and in the app's Settings**,
  one preference: guides are easy to miss from the reader alone. Settings
  never offers it while there is no guide the reader could see.
- **The now-playing rules are pure and tested** (`lib/src/logic/`): which
  guide a chapter shows (the playing class's series, else the reader's
  teacher's, else, where the app wants it, any teacher's; never a teacher's guide over another teacher's playing class),
  which block a class is on (the reader's follow-along rules: the intro
  holds the first block, a gap holds the last one started, past the last
  block none, the first in document order wins an overlap), which phrases
  it is saying and where a section starts in the classes
  (`audio_anchors.dart`), the guide flattened into list items, and the
  contents' rows and which one is current (`guide_contents.dart`), and
  what a play from the guide holds the guide on, and until when
  (`guide_focus.dart`: what the listener played stays where it is while
  the class is in it). Widgets and the pane must use them, not re-derive
  them.
- **What it takes from the host** (spec §8) is text_shell's public seam
  only (`text_shell.dart`, `text_shell_plugin.dart`): its providers for
  what it reads, app_core's player, and `ReaderScope` for everything it
  does to the reader (plays, reveals, notes, reflows), so the shell's
  rules stay the shell's. Colours and the book's face come from the
  shell's `ReaderColors` (whose palette picks `StudyColors`' set; the app
  registers no theme extension) and `hebrewStyle`. If it needs more, widen
  the seam generically in text_shell, not with study-guide code there.
- **A class's intro is the text's rule, applied at its first block.**
  Many classes talk a while before the first block the guide was written
  from. A play from that block (or anything of the class before it) tells
  the shell it is the first of the class here (`playAt`'s `first`), so a
  short lead-in plays and a longer one is offered, as from the class's
  first line in the text; the block shows the shell's "Start of class"
  row when the shell would offer one (`lib/src/logic/class_starts.dart`).
  Never re-derive the snap or the offer here.
- **The text pane is the host's, untouched.** `wrapBody` places it once in
  every layout (stacked, side by side, guide alone with the text
  offstage) so it stays mounted, and only through `reflow`, so it keeps
  its place. Its follow-along (and quiet window) are the host's; the
  guide's own follow is the pane's and never moves the text.
- **Keeping text and guide together is opt-in** (a preference, flipped
  from the reading options or the divider's chain link; never in the
  guide-alone layout). It matches passages, not offsets, once the
  pane the reader scrolled comes to rest, and it moves the other pane
  only through the seam (aligning the text, holding its follow along).
  Only the reader's own scrolls lead, never a pane's following, a reveal
  or the other pane's move, so nothing echoes. The coordination lives in
  the plugin's bindings (`lib/src/plugin/scroll_together.dart`); the
  pane and the split only take what they need as data and callbacks, and
  what a guide item stands for in the text is `GuideItems`'. The design
  is §3 of the spec.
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
real exports (its `data/dist/v1/study/`): the public and advanced indexes
as they are, and markel-advanced's chapter 9 trimmed by
`tool/trim_fixture.dart`. The export
is the source of truth for the shapes: when it changes, rebuild the
fixtures with that tool rather than editing them by hand.

No code generation: plain Riverpod providers.
