# Study Guide View: design spec (lessons2, closed beta)

> **Superseded (later in November 2026):** the closed beta, its build flag,
> release channels and CI gate, and the study-beta export are gone. Every
> build reads `/data/v1/study/`: the public series' index and the advanced
> series' (`index-advanced.json`), both public edition; the advanced series
> are hidden until a reader unlocks them in the plugin. Everything below
> about the beta, `feature_flags`, `tool/ci/` and `/data/study-beta/` is
> history. Current rules: `packages/study_guide/CLAUDE.md`.
>
> **Update (November 2026):** the study guide now ships in every build,
> reading the public edition (`/data/v1/study/`) of the series whose
> teacher allowed publication; only the beta export of every series stays
> closed-beta only, behind `studyBetaEnabled` (`StudyEdition` in
> `packages/study_guide`). The beta export is now in the same v1 shape, at
> `/data/study-beta/v1/study/`, and both are read with
> `shaar_hayichud_data`'s generated (strict) models: the hand-written
> lenient models and the separate beta index format below (D10, §6) are
> gone. The gate below describes that beta. Current rules: "Closed beta" in
> `apps/shaar_hayichud/README.md` and `packages/study_guide/CLAUDE.md`.

I didn't modify either repo. Everything below comes from reading lessons2 (`CLAUDE.md`, `packages/text_shell/CLAUDE.md`, `reader/*`, `pages/chapter_reader_page.dart`, the app_core playback state, the app bootstrap and the workflows), shaar-hayichud-sections (`data/study/*`, `STYLE.md`, `study.ts`, the README's Study guides section, the Dart loader and snapshot, the site headers) and the demo (`docs/spec.md`, `Unit.astro`, `Concept.astro`, `player.ts`, `global.css`).

## 0. Findings that shape the design
- **No "back to now" button exists today.** The reader uses a 5 s quiet window (`ScrollQuiet` in `reader_model.dart`). After a scroll by hand it catches up on its own (`_follow` in `chapter_reader_page.dart`).
- **The reader lays out every line eagerly.** It is a `SingleChildScrollView` + `Column` and scrolls with `Scrollable.ensureVisible` on GlobalKeys. That works for about 150 lines. Neither `scrollable_positioned_list` nor `super_sliver_list` is in `pubspec.lock`.
- **Study data size.** There are 7 chapter files for `markel-advanced`: 1–5, 9 and 10, 65–130 KB each, 57–136 blocks per chapter. The longest block is 243 words.
  - Every block has `audio[0]` with `start`/`end`. Only one block has a second audio entry.
  - Gaps between consecutive blocks are 0–7 s, so blocks tile the class. A few files are out of time order, and `outOfPlace` exists in the schema.
  - `join: true` is common (up to 65 per chapter).
  - Inline Markdown in use is only `**bold**`, `*italic*`, nesting like `**…*tzimtzum***`, and `\n\n` paragraphs. `[...]` is literal editorial brackets; there are no links.
- **Study files are committed to the sections repo, which is public on GitHub.** The data build never publishes them to `dist/v1`. So "private" today means unlisted and unversioned, not secret.
- **`shaar_hayichud_data` and `shaar_hayichud_snapshot` are public pub.dev packages.** Study data must never go into either.
- **No compile-time flag exists yet in lessons2.** The only `fromEnvironment` is in a demo integration test. Branch previews build with plain `flutter build web --release --wasm`.
- **Markel transcripts are already published.** Series `"37"` is allowlisted in `audio-publish.json`. Word-level times therefore exist, but block prose is reworked rather than verbatim, so word-level highlighting inside a block is not meaningful (see §4).

## 1. Decisions at a glance (D = decided, Q = open question)
- **D1 – Toggle:** a "Study guide view" switch in Reading options (the "Aa" sheet or popover). It is a stored preference. It is always toggleable, and its subtitle explains when it can't apply.
- **D2 – Which guide:** the guide of the playing class's series on this chapter. If nothing playing reads this chapter, use the reader's teacher's guide, with nothing marked as now playing. If neither exists, show the normal reader.
- **D3 – Scope:** the guide pane shows the whole chapter's guide for that series, which covers all its classes on the chapter. The playing class is the focus. Blocks from the series' other classes look the same but carry a hollow play button that switches class. A thin "Class 2 · Tape 015" divider marks where the next class takes over.
- **D4 – Layout:** split. Phones and portrait tablets stack the text above the guide, with the text taking about a third by default (38%: at exactly 1/3 the chapter heading left two or three Hebrew lines at the top of a chapter on a phone) and a draggable divider. Wide screens (≥ 900 px, or landscape phones under 480 px tall) put the panes side by side: Hebrew on the right, guide on the left.
- **D5 – Two highlight languages:**
  - Amber fill means "this line is being read". It is the existing `ReaderColors.followFill`, used in the Hebrew pane and on the translation phrases of that line.
  - An amber start-edge rail that fills top to bottom as the class moves through the block means "the teacher is on this block".
  - Amber is used for nothing else. Callout tints avoid it.
- **D6 – Play affordance:** a play button in the block's start margin, labelled with its time ("4:28"). Tapping it plays the class from the block's `start`. Taps on prose do nothing, so text selection and scrolling stay safe.
- **D7 – Follow along:**
  - The Hebrew pane keeps the host's behaviour unchanged (5 s quiet window).
  - The guide pane pauses following on a manual scroll. It shows a "Now playing ↓/↑" chip and resumes when that chip is tapped, when any play action happens, or when the user scrolls the current block back into view.
  - Both panes obey the toolbar's Follow along switch. When it is off, there is no highlight and no auto-scroll, as in the reader today.
- **D8 – Granularity:**
  - Block level, with a time-proportional progress rail.
  - Phrase level for the translation, mapped via lines: phrases of the current line get the amber fill.
  - A passage's phrases come before its blocks, so follow (which keeps the current block 15% down the pane) leaves them above the view. As implemented, the current block therefore carries a "Now reading" line above it: the current line's phrases, with the amber fill, shown only while its passage's phrase table isn't wholly in view and its translation is open. While guide follow is paused it stays on the block it was on, with the same rows, so the list never changes height under the reader.
  - No word-level highlighting in prose.
- **D9 – Sensitivity:** the beta shows the text as written. The parser keeps `sensitivity` so a public edition can apply `replace`/`omit` later. Nothing is shown to listeners.
- **D10 – Data:** the data build exports an enriched, unversioned copy to `/data/study-beta/`. The site deploy publishes it with `noindex`. The app fetches it only when the flag is compiled in and caches it in its own Hive box.
- **D11 – Feature flag:** `studyGuideEnabled` in `packages/feature_flags`. The app registers the plugin only under it, so the code is tree-shaken from builds without the flag.
  - **As implemented (this replaces the original plan, which also turned it on for branch previews and the internal tracks):** only the `closed-beta` release channel has it (Play's `alpha` track and TestFlight's internal testers), plus a debug run on a developer's machine with `STUDY_GUIDE=true`. `tool/ci/flutter_build.sh` sets the flags from the channel.
  - **Later, by the owner's decision:** branch previews (unlisted pages.dev URLs) have it too, so the owner can review the UI (channel `preview`, reading `/data/study-beta/` from `STUDY_DATA_BASE` when set).
  - **Off:** production web (`deploy.yml`), store releases and any local release build. `tool/ci/verify_gate.sh` fails any of their builds that holds the study guide's code.
- **D12 – Package:** `packages/study_guide` in lessons2, plugged into text_shell's reader seam. It owns its own Hive boxes and its own theme extension.
- **Q1:** Should the beta show reviewers a small ⚑ on flagged blocks (reason as a tooltip)? Default is no.
- **Q2:** Should the chapter overview appear (collapsed) at the top of the guide? Default is yes, collapsed. Terms, review questions, notes and omitted are never shown (no glossary).
- **Q3:** Is "unlisted URL" enough privacy for the beta? It adds no exposure beyond the public repo. If the sections repo ever goes private, put `/data/study-beta/*` behind Cloudflare Access with a service token.
- **Q4:** Should the wide-screen side (Hebrew right) be configurable? Default is no.

## 2. Screens and states

### 2.1 Reading options (sheet on phones, popover on wide screens)
```
 A   100%   A
 (Auto)(Light)(Paper)(Dark)
 Section headings                         [on]
 Study guide view                         [off]
   Translation and explanation of the class,
   under the text.                          <- available
 Translation in the study guide           [on]   <- only while the view is on
   The passages' English, phrase by phrase.
```
The subtitle depends on the state:
- **Unavailable for the current context:** "Only for classes that have a study guide (Rabbi Markel, Advanced: chapters 1–5, 9, 10). Turn it on and it shows when you play one." The chapter list comes from the index.
- **Index not loaded yet:** "Checking for a study guide…"
- **Index unreachable and nothing cached:** "Needs a connection the first time."

The row is contributed by the plugin through the host seam, with key `ValueKey('reading-study-guide')`.

**As implemented**, a second row, "Translation in the study guide" (`ValueKey('reading-study-translation')`, stored preference `studyGuide.translation`, on by default), shows only while "Study guide view" is on. Off, the guide has no phrase tables and no "Now reading" line: its explanation alone, beside the text. Turning it off or on keeps the guide's place (the item at the top of the pane stays there; a phrase table that goes gives its place to its passage's header). The per-passage disclosure below still folds a single table while it is on.

**As implemented (later)**, a third row, "Keep text and guide together" ("Scrolling one brings the other to the same passage.", `ValueKey('reading-study-together')`, stored preference `studyGuide.scrollTogether`, off by default), after "Translation" and also only while the view is on. The same preference is a chain-link toggle beside the divider's grip in both split layouts (linked or unlinked; its tooltip and label are the row's name, with `toggled` semantics), shown whether on or off; the guide-alone layout has no divider and never keeps the panes together. See "Keeping text and guide together" in §3.

### 2.2 Phone portrait (preference on, guide available)
```
┌──────────────────────────────┐
│ Toolbar (teacher · class · follow · Aa)
├──────────────────────────────┤
│           Chapter 9          │  Hebrew pane: the host's reader, unchanged
│  ...והתירוץ לכל זה הוא ענין ▌│  (▶ = play, tap = show in guide)
│     הצמצום כידוע, דאם היה... │  ~1/3 of the body
├────────────═══───────────────┤  divider: 24 px hit area, 32x4 grip
│ ≡ The answer is tzimtzum   ⌃ │  pinned strip: current section title (tap opens Contents; ⌃ folds)
│ ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│ והתירוץ לכל זה…    ⤴         │  passage header: incipit (RTL serif); tap scrolls Hebrew pane
│   והתירוץ לכל זה הוא ענין     │  phrase: Hebrew small, muted, end-aligned
│   The answer to all this is   │  English (amber fill when its line is current)
│   the *tzimtzum*…             │
│ ▶ ┃ **The answer…** If it      │  block: play button in margin + rail
│3:37┃ really worked by cause…   │  rail fills while it plays
│ ▷  ╭ Mashal · The film in the ╮│  card with sage tint; hollow ▷ = other class
│    │ projector …               ││
│    ╰───────────────────────────╯│
│              [ Now playing ↓ ] │  appears only when follow is paused
├──────────────────────────────┤
│ mini player (shell)           │
└──────────────────────────────┘
```

### 2.3 Wide (≥ 900 px) and landscape phones
```
┌──────────────── toolbar (full width) ────────────────┐
│ Guide pane (LTR, max 680 px)   ║  Hebrew pane (RTL)   │
│ sections / passages / blocks   ║  ~42 %, draggable    │
│ phrase table in 2 columns:     ║                      │
│  English | Hebrew              ║                      │
└──────────────────────────────────────────────────────┘
```

### 2.4 Guide pane item order
1. **Header (always first):** the guide title (from `title`). Below it, small: "Rabbi Yossi Markel · AI draft, not reviewed" (from `status` and `provenance`; the demo's non-dismissible draft notice, shrunk). Then "Chapter overview ▸", collapsed, and beside it "≡ Contents" (§2.6; none for a guide without sections).
2. **Per section:**
   - A section title in titleMedium, bold. Tapping it collapses or expands the section (chevron, `expanded` semantics).
   - "In short:" plus the `summary`, as a quiet callout (the demo's style).
3. **Per passage:**
   - **Header:** an incipit (the first ~5 Hebrew words of the passage's first line, from the host's chapter model) with a ⤴ "Show in text" icon.
   - **Phrases:** a phrase table with a "Translation" disclosure, expanded by default (none at all with the "Translation in the study guide" option off, §2.1).
   - **Blocks.**
   - **`skip: no-recording`:** one muted line, "No class recording covers this passage", with any phrases collapsed.
   - **`skip: read-only`:** phrases only.
4. **Lecture divider:** placed where passage order moves to a class other than the previous block's, reading "Class 2 · <part title>". A part title that only numbers the class ("Part 2") gives way to the recording's file label ("Class 2 · Tape015 Side1").
5. **Footer:**
   - **Normally:** previous/next chapter links.
   - **When the playing class continues into another chapter and is past its last block here:** a pinned bar at the foot of the guide pane, "The class continues in chapter 10 · Open", which uses the host's `openChapter`.

### 2.5 Block treatments
Colours come from a `StudyColors` ThemeExtension with light, paper and dark variants. Tints are never amber.

| kind | treatment |
|---|---|
| explanation | Plain prose. A `join` block follows the previous block with no gap and still has its own rail and play button. |
| mashal | Sage-tinted card. Lead line "MASHAL · {title}" (labelSmall caps, sage ink). |
| story | Slate-blue tinted card. "STORY · {title}". |
| digression | Outlined card (no fill). "DIGRESSION · {title}". Collapsible, expanded by default; when collapsed it shows the title and word count. |
| keyPoint | 3 px onSurface start rule. Bold lead "Key point:". |
| question | Lead "Q (asked by a student / the teacher's question):" followed by the `question` in semibold italic, then the answer prose. |
| avodah | Lilac start rule. Lead "In practice:". |
| aside | bodyMedium, onSurfaceVariant. Lead "Aside". |
| recap | onSurfaceVariant. Lead "Recap". |

Tint values. Each must be checked for 4.5:1 body-text contrast in every palette:
- **Light:** sage bg `#EEF5EC` / rule `#6E9A6A`; slate `#EDF1F7` / `#6C7FA6`; lilac rule `#8E7BB0`.
- **Paper:** the same hues blended 10% toward the paper surface.
- **Dark:** the hue at alpha 0.14 over the surface, with rules 2 steps lighter.

Now-playing styles:
- **Current block:** `followFill` at about 60% of its alpha over plain blocks; cards keep their own tint. A 3 px start rail in `followBar`. The rail fills from top to bottom as `(pos − start) / (end − start)`, and the unfilled part is drawn at 25% alpha.
- **Current phrases:** a rounded `followFill` behind the English and Hebrew phrase text of the current line, and of a phrase the class is saying (its time span holds the position).
- **Passage header:** gets a small amber dot while it holds the current line, just before the incipit's Hebrew (beside its ⤴ button).

Typography:
- English uses the app's sans: bodyLarge at 16 × the reader `fontScale`, line height 1.5.
- Hebrew phrases and incipits use `hebrewStyle` at 0.85 × 21 × fontScale.
- The guide's title is titleLarge, titleMedium in a pane under 600 px wide; the status line is short ("Rabbi Yossi Markel · AI draft, not reviewed").
- No third typeface, per text_shell's rule.

Directionality:
- Guide pane: `Directionality.ltr`.
- Hebrew phrases: wrapped in `Directionality.rtl`, end-aligned on phones, in the right column on wide screens.
- Margins: use `EdgeInsetsDirectional` so the play margin sits on the start side.

Inline Markdown: a small hand-written parser in the package turns `**`, `*`, nesting and `\n\n` into `TextSpan`s. An unmatched `*` stays literal. Don't use `flutter_markdown`: it is discontinued and pulls in legacy material.

### 2.6 Contents
A quick way to see the guide's headings and move between the guide and the class. It opens from the header's "Contents" button and from the pinned strip's body (the strip's own ⌃ button folds the section and jumps to its title). Both live inside the pane: `ReaderPlugin` has no toolbar seam, and text_shell needs none.

- **Presentation, the "Aa" rule (600 px window width):** a modal bottom sheet on a phone (root navigator, drag handle, height fitting its rows up to 85% of the screen, then scrolling); on a wider window a `MenuAnchor` popover at the pane's top-start, under the strip, `min(440, pane − 16)` wide and at most `min(70% of the window, pane − 24)` tall, with a ✕ (Esc and an outside tap close it too). Not a side panel.
- **Rows** (pure: `logic/guide_contents.dart`): one per section, with its titled meshalim, stories and digressions nested under it. Consecutive blocks of the same kind and title in a section are one row (a long mashal cut into blocks), whatever untitled blocks lie between; a block of another title is its own row even when it runs on in the paragraph (`join`). Untitled ones and other kinds aren't listed. No class dividers: guide order isn't class order.
- **Each row's trailing item is its `PlayPill`:** "Class 2 · 14:05" in a guide of more than one class (its place in the index's `lectures`), else "14:05"; filled for the playing class, hollow for another. A section's start is `sectionStart`, a row's its first block's main audio; without one, no pill.
- **Where the class is:** the row whose blocks hold the current block, else its section's row, gets the current `SectionTitle`'s treatment (`followFill` at 60%, a static `followBar` rail); a marked titled row's section shows the passage header's amber dot. It moves live; none without a current block (nothing playing, another series, Follow along off).
- **Opening:** the rows are built at once (some fifty at most); the list opens with the marked row a third of the way down (else the strip's section), and focus on it.
- **Sizes:** section rows titleSmall w600, wrapping, at least 48 px; titled rows "MASHAL · {title}" (the label in its card's ink), two lines at most, indented 16 px, at least 44 px. At a text scale where a 14 px label passes 20 px, the pill drops under its title. The app's text scale, not the reader's `fontScale`.

## 3. Interactions
- **Play from a block:**
  - Tapping the margin button calls `host.playAt(block.lecture, start)`. The class is loaded if it isn't already, then seeks and plays.
  - It counts as an explicit choice, so the Hebrew pane reveals the class's line as with `_reveal`. The guide itself stays where it is, on the block played (its focus, below), even while the seek is on its way.
  - A tap on the current block's button restarts the block (icon `replay`).
  - Semantics labels: "Play from 4:28", or "Play class 059 from 2:14" for another class.
- **Back to the spoken word (as implemented):** every place the guide knows where the class says something has a play button calling `playAt`, so an idea seen in the guide is one tap from hearing him say it. A phrase with audio (where the teacher gives its English) gets a compact button with its time in the same start margin as blocks (none for a phrase he only reads; its margin stays empty so the rows line up); the phrase being said shows `replay`. A section title has a small play pill from its first audio-anchored item in class order (`sectionStart`). The opened overview has "Hear him sum it up" with a pill per `overviewAudio` entry. Labels as for blocks ("Play from 0:39", "Play class 059 from 0:39"; a section's "Play this section from 0:07"). Each is a play from the guide: the guide holds on what was played (its focus, below).
- **Phrase or incipit tap:** calls `host.revealLine(lineId)`, an explicit reveal that scrolls even inside the quiet window, and briefly marks the line (the host's existing 3 s mark). No audio. Lines are only ever played from the Hebrew pane, as today.
- **Hebrew line tap:** plays nothing; only the line's play button plays (and, being a play, resumes guide follow). A tap on the line's words (`ReaderScope.taps`) shows its passage in the guide, 15% down (unfolding a folded section), and pauses guide follow like a scroll by hand, unless it is a line being read, which resumes it. The Hebrew pane never moves.
- **Guide follow:**
  - When the current block changes, or on resume, animate (350 ms, or a jump under `MediaQuery.disableAnimations`) so the block's top sits 15% down the pane. A block already wholly visible doesn't move.
  - A block taller than the pane aligns to its top, and there is no continuous scrolling within it.
  - *Focus (a play from the guide).* What the listener played (a block, a phrase, a section's title, the overview, a "Start of class" row, a contents row's ▶) stays where it was when they played it: the guide holds on it (`GuideFocus`, §4) while the class is in it, from the play (through the wait for the seek or a class loading) until the class leaves it, and following neither moves the list nor places the line being read's translation meanwhile (the one already shown is kept as it is). It ends when the class leaves what was played, on a scroll by hand, a play from the text, a line or contents row tapped, or another guide; following then catches up, moving only if the block the class is on is out of view. A play the shell can't make leaves the guide as it was.
- **Pausing guide follow:**
  - A drag, fling or wheel scroll in the guide pane pauses follow. The "Now playing ↓/↑" chip appears; its arrow points to where the block is.
  - Follow resumes on a chip tap, on a play from the text, or when the current block becomes wholly visible through the user's own scrolling. A play from the guide ends the pause too, holding on what was played (the focus).
  - While paused, the highlight still moves; only the scrolling stops.
  - Scrolling the guide does not affect the Hebrew pane, and the reverse also holds, unless the reader keeps them together (below).
- **Contents, a row tapped:** the contents close and the row is shown in the guide (a section's title at the top, a titled row's first block 15% down), by a jump. It is explicit, so it unfolds its section, and a folded digression it lands on. With a block current, a jump elsewhere pauses guide follow like a scroll by hand (the chip shows); the marked row is "back to now playing": follow resumes on the current block, with no chip. The Hebrew pane never moves, unless the panes are kept together: then it aligns to the row's passage.
- **Keeping text and guide together (as implemented, optional, off by default):** scrolling one pane brings the other to the same passage once the first comes to rest.
  - *Matching by passage, at fixed anchors.* The text's anchor is the first line whose top is at or below a quarter of its pane (where a line opened at goes); the guide's is the item spanning 15% of its pane (where following puts a block). From the text, the anchor line's passage header (a folded section's title) goes to 15% of the guide; a line no passage covers counts as the nearest line before it that one does, else the guide's first passage. From the guide, the anchor item's passage's first line goes to a quarter down the text: a phrase table or block uses its passage, a section's title or summary (folded or not) its first passage, a lecture divider the block after it, the guide's header the top of the text; an item with no lines moves nothing.
  - *Settle, don't track.* The other pane moves once the scrolled one has been idle for 250 ms (every scroll update or wheel event starts the wait again, so a finger resting mid-drag counts as at rest and a fling only once it ends), over 300 ms, or by a jump under reduced motion. There is no continuous mode.
  - *Only the reader's scrolls lead:* drags, the wheel or a trackpad, and the keyboard. Follow along, reveals, keeping the place on a reflow, opening at a line, the other pane's own move, the list's corrections, selection autoscroll and screen-reader scroll actions never do. The pane that last had a pointer down, a wheel event or a scroll key leads, through its own fling; touching the other pane mid-move stops that move and makes it the leader. The text reports why it last moved through the seam (`ReaderScope.view`); the guide's own moves are known to the plugin.
  - *Hysteresis.* Nothing moves when the other pane already shows the passage: its own anchor is in it, or in the guide its header or its first block is wholly in view, or in the text any of its lines lies within the middle 70% of the pane. Nothing is remembered between syncs (an earlier "same passage as last time" shortcut went stale whenever a pane moved some other way, a line tap or its own following, and left the panes disagreeing). A block taller than the pane keeps the anchor, so scrolling inside it never moves the text. The guide never unfolds a section or digression for it: it lands on the title.
  - *Playing.* Each pane still follows the class by itself; following never drives the other pane. When the text leads, the guide moves and pauses its following (the chip shows) until the text's own following comes back after its quiet window, and then resumes too. When the guide leads, the text holds where it was sent (`ReaderScope.pauseFollow`, past the 5 s window) until the guide resumes, however it does (the chip, any play, the current block scrolled back into view, the marked contents row, a line being read tapped, another guide swapped in; a guide-led move that leaves the guide following lets go too); the text also lets go by itself on any play and when the reader scrolls the followed line back into view.
  - *Explicit links stay as they are.* A line tapped, a phrase or incipit tapped, and folding trigger nothing more. A contents row shown in the guide also aligns the text to its passage.
  - No margin bracket and no announcements.
- **Contents, ▶ on a row:** the contents close, its section unfolds, the row is shown at once (as a row tap shows it) and the class plays from there (`playAt`), the guide holding on it (the focus).
- **Contents, the guide swapped while open** (another guide for the chapter): they close, their rows being the old guide's.
- **Collapsed sections or digressions:** follow never expands them. When the current block is inside one, the header shows the rail and progress instead.
- **Divider:**
  - Drag clamps the text pane to 20–70% of the body. Double-tap resets to the default (38% stacked, 42% side by side).
  - The ratio is persisted, separately for stacked and side-by-side layouts.
  - Semantics: `slider` with value "Text 38%" and increase/decrease actions in 5% steps.
  - On every resize the host's text pane keeps its place with `keepPlace()`, as it does on font changes.
- **Paused:** the highlight stays at the paused position and the rail stops.
- **Nothing playing, or a class not in the guide's series:** no now-playing state and no follow.
- **Lecture changes:**
  - Autoplay to the next class on the chapter: the same file, so the highlight jumps to that class's first block and follow scrolls there.
  - A switch to another teacher without a guide: the layout collapses to the normal reader, and the host's `note()` shows "No study guide for this class; showing the text" once for that lecture.
  - A switch to a teacher with a guide: the guide is swapped in place and scrolled to the current block.
- **Intro, gaps and omitted stretches:**
  - Before the class's first block here, its first block is current.
  - Between blocks, and inside an `omitted` stretch, the last block started stays current with the rail full.
  - This mirrors `followSpans`.
  - After the class's last block on this chapter, there is no current block. If the class continues in another chapter, the continue bar shows.

## 4. Now-playing logic (pure, unit-testable)
- **`BlockTimeline`:** built per (guide, lectureId) from every block's `audio` entries for that lecture, sorted by `start`.
- **`currentAt(seconds)`:** returns `(itemIndex, progress)`. It uses binary search over the timeline.
- **Two entries covering the same moment** (a recap or `outOfPlace`): the first in document order wins.
- **Driving rebuilds:**
  - The pane watches `playbackProvider.select((s) => (lectureId, currentAt(position).itemIndex, isPlaying && !isLoading))`, so it rebuilds only when the block changes.
  - As implemented: while the position is pending (the player loading or buffering, or playing at zero, which is what app_core reads until a newly loaded class's start is in place), the block and its rail hold what they showed, within the same guide. Otherwise a block play of a class not yet loaded would first show that class at zero (its intro, the first block), mark it and scroll there, then back.
  - Only the current block's rail listens to position, through a `ValueListenable<double>` fed by `ref.listen`.
- **`GuideFocus`** (`guide_focus.dart`): what a play from the guide holds the guide on, and for how long. It holds from the play's start (the class's start when the play is its first here, the intro rule) until the next block of the class starts after what was played: a block's own stretch (even where an earlier block's overlaps it), a phrase's or a section title's block there, the overview's own audio. Positions not yet known (pending) change nothing; until the player reports one inside it, others are its old ones; once inside, leaving it ends the focus. The marked block stays the timeline's.
- **Current phrases:** come from the host's followed-span line IDs and `phrase.lines` (precomputed in the export, §6), plus the phrases whose own audio span holds the playing class's position (`PhraseTimeline`, held while the position is pending like the block).
- **Word-level highlighting: rejected.** Block prose is rewritten speech, so transcript words don't correspond to displayed words. A "Show what was said" transcript drawer per block is possible later (Markel transcripts are published), but it is out of scope.

## 5. Performance
- **The guide is too big to lay out eagerly.** It runs to about 20k words of prose plus 300 phrase rows. Flatten it to a list of items (header, section, summary, passage header, phrase group, block, divider) and render it lazily.
- **Decision:** `CustomScrollView` + `SuperSliverList` (`super_sliver_list`). It gives `ListController.animateToItem(index, alignment:)` and `visibleRange` with unknown extents, and the pinned section strip is computed from `visibleRange`.
- **Fallback:** `scrollable_positioned_list` (`ItemScrollController.scrollTo`, `ItemPositionsListener`). The flattened model makes the two interchangeable.
- **Spike first:** confirm `animateToItem` precision on chapter 10 (136 blocks) on a low-end Android and on web wasm.
- **Spike outcome (implemented):** `scrollable_positioned_list`. On its own, `super_sliver_list` placed any item of chapter 10's 238 exactly (to the pixel, revealing the item's top rect). Inside the pane, though, a jump to a far item whose offset was still estimated made a large scroll correction that the viewport didn't apply, and the list sprang back to the top. `scrollable_positioned_list` lays out from the item it is sent to, so following lands exactly whatever the items before it measure, and its item positions give the "wholly in view" check, the chip's arrow and the pinned section title. Not yet checked on a low-end Android or web wasm.
- **Inline spans:** parse each block's spans once per guide load (memoised in the model), not in `build`.
- **The Hebrew pane stays the host's eager Column.** In the split it simply has a smaller viewport, and `bringIntoView` and `isVisible` still work.

## 6. Data: getting study files to the app
**Recommended (D10): an unlisted path in the site deploy.**
- **New `data/tools` step:** `yarn build-data` also writes `data/dist/study-beta/`, which is not under v1 and not in the snapshot. The site build copies it to `/data/study-beta/`.
- **`index.json` shape:**
  `{ generated, series: [{ id, catalogSeriesId, teacher, title, chapters: { chapter_09: { file, status, lectures: [{ id, start, end, continuesIn? }] } } }] }`
  - `start`/`end` are the class's part on the chapter, from `chapterWordRange` → times.
  - `continuesIn` is the next chapter key when the class reads on.
  - The app maps a playing lecture to its guide through this index alone: it knows the lecture ID, finds the entry listing it for this chapter, and gets the series.
- **`<series>/<chapter>.json`:** a trimmed, enriched copy of the study file.
  - **Kept:** title, status, overview, sections → passages → phrases and blocks, with `sensitivity` intact.
  - **Added:** `phrases[i].lines` (line IDs the phrase overlaps, computed from character offsets against the chapter text, which the tools already hold). Block `audio` keeps only `{lecture, start, end}`.
  - **Phrases** carry only the teacher's own English from the class: `en` is absent where he reads a phrase without translating it (the row is the Hebrew alone; a passage none of whose phrases he translates shows no translation at all, neither its table nor above the current block), and a translated phrase has `lecture`, `start` and `end`, where in the class he gives it (parsed, not yet shown). A passage no class reads has no phrases.
  - **Dropped:** `words`, `transcriptionId`, `provenance` details, `terms`, `reviewQuestions`, `omitted`, `notes`.
  - The export runs only on files that pass validation. "Stale" files are still exported, because a stale file only warns in the build.
- **`site/hugo/static/_headers`:** add
  ```
  /data/study-beta/*
    X-Robots-Tag: noindex
  ```
  The existing `/data/*` rule already gives CORS and short caching. (As implemented, no `robots.txt` Disallow: a crawler that may not fetch the files never sees their `noindex`, and a disallowed URL can still be indexed by URL alone.)
- **App side:**
  - **Fetch:** `PublishedStudySource` (in `packages/study_guide`) uses `http` against `DataUrls.siteBase` + `/data/study-beta/`, and is created in bootstrap only when the flag is on.
  - **Cache:** its own Hive box `study_cache`. Read the cache first, refresh in the background once per run, and apply the new copy the next time a guide is opened. No mid-view swaps, matching the shell's "content not swapped mid-session" rule.
  - **Failures:** a 404, offline or a parse failure reads as "no guide".
  - **Schema:** parse leniently (unknown keys ignored) and reject `schemaVersion != 1`. Models are hand-written in the package, covering only the fields used. Don't add them to `shaar_hayichud_data`: that package is public, versioned and generated from the v1 schema.
- **Trade-offs:**
  - **For:** no pub.dev release is needed to update guides (drafts change daily), and the files are validated and enriched by the build that already checks them.
  - **Against:** the first view needs a connection, and the files are readable by anyone with the URL. The latter matches the public repo, so there is no new exposure.
- **Rejected:**
  - (a) **Bundling in a beta package.** Flutter assets can't be conditional on a dart-define, so they would ship in every build, and a pub.dev package would make them public and versioned.
  - (b) **raw.githubusercontent.com on master.** It needs zero sections work, but serves unvalidated mid-edit drafts with no index, no phrase→line mapping and rate limits. It is acceptable only for a one-day UI spike.

## 7. Package structure (lessons2)
```
packages/study_guide/
  lib/study_guide.dart          exports: StudyGuidePlugin, StudyGuideSource, PublishedStudySource, studyGuideOverrides(...)
  lib/src/model/                study_index.dart, study_chapter.dart (lenient fromJson), inline_markdown.dart
  lib/src/data/                 study_source.dart (interface), published_study_source.dart, study_cache.dart (Hive 'study_cache'),
                                study_settings.dart (Hive 'study_settings': enabled, stackRatio, sideRatio; plain values)
  lib/src/logic/                block_timeline.dart, guide_items.dart (flatten), guide_choice.dart (which series/guide, availability reason)
  lib/src/providers/            study_providers.dart (index, guideFor(chapterKey), availability(chapterKey), now(chapterKey), settings)
  lib/src/widgets/              split_layout.dart (pure: two children, ratio, axis, onRatio), study_guide_pane.dart,
                                block_view.dart, phrase_table.dart, now_playing_chip.dart, study_colors.dart (ThemeExtension, 3 palettes)
  lib/src/plugin/               study_guide_plugin.dart (implements the host seam)
  test/
```
- **Dependencies:** `app_core`, `text_shell` (public API only), `material_ui`, `flutter_riverpod`, `hive_ce`, `http`, `super_sliver_list`, `clock`.
- **Widgets stay pure** (data and callbacks), with the plugin binding them to providers, matching the workspace layering.
- **App wiring (`apps/shaar_hayichud`):**
  - In `bootstrap.dart`, under `if (studyGuideEnabled)`: add `...studyGuideOverrides(source: PublishedStudySource(...), settings: await HiveStudySettings.open())` and register the plugin with text_shell's plugin list. Register `StudyColors` in the themes, or let it fall back by brightness.
  - As implemented: workflows never pass build flags. The closed-beta workflows build through `tool/ci/flutter_build.sh closed-beta`, which alone turns the flag on; `branch-preview.yml`, `deploy.yml` and the store releases build other channels, and `verify_gate.sh` checks every build (D11).
  - No `release_notes.json` line while the feature is beta-only.

## 8. Contract needed from the host (text_shell's pluggable seam)
This is stated as needs, not current internals, because text_shell is being refactored.

**As implemented**, all of it is text_shell's public seam (`text_shell.dart`, `text_shell_plugin.dart`): the plugin is a `ReaderPlugin`. Its reading option is a `ReadingOption`; its layout is `wrapBody` (the host's body is placed once in every layout, and every change of layout or split goes through `ReaderScope.reflow`, which keeps the text's place); the followed lines, the reader's plays and the line it opened at come through `ReaderScope`; the actions are `ReaderScope.playAt`, `revealLine` and `note` (and, for keeping the panes together, `alignLine` with what is in view and why it moved, `view`, and a hold on follow along, `pauseFollow`/`resumeFollow`/`followPaused`), and chapters open through `TextRoutes`; the theme is `ReaderColors` and `hebrewStyle`; its preferences are `TextPref`s. The list below is the original statement of needs.

1. **View option:** the plugin contributes widgets to Reading options. They are built inside the sheet or popover route, so they must watch their own providers, as `_ReadingOptionsBinding` does today.
2. **Layout:** `Widget? layout(BuildContext, ReaderContext ctx, Widget textPane)`.
   - The host builds its text pane (scroller, follow-along, selection, taps, chapter nav) as an opaque widget, and the plugin places it. Returning null means the default layout.
   - The host must keep `textPane`'s state across layout changes: a GlobalKey or the same element position, so toggling doesn't lose the scroll position. On resize the host calls `keepPlace()`.
3. **Read-only state (providers or `ReaderContext`):**
   - **Chapter text model** with line IDs and text, in order: today `chapterProvider(key)` / `readerSectionsProvider(key)`.
   - **Currently followed line IDs:** the follow-along span, already gated by the Follow along setting (today `readerFollowedSpanProvider`).
   - **The follow-along setting itself.**
   - **The teacher in effect:** catalog series ID (today `readerTeacherProvider`).
   - **`fontScale`.**
   - **Playback** from app_core's `playbackProvider`: `currentLecture.id`, `position`, `isPlaying`, `isLoading`.
4. **Actions:**
   - **`playAt(lectureId, Duration)`:** goes through text_shell's playback so the chosen-class rules, supersede counting and the "From start of class" offer stay right. It loads and seeks if needed, plays, and returns false if the class is unavailable. This is new: today the host has `selectClass` and app_core's `playFrom`, but no combined call.
   - **`revealLine(lineId)`:** an explicit reveal plus the brief mark. It ignores the quiet window.
   - **`openChapter(key, {lineId})`.**
   - **`note(String)`:** the reader's own snackbar.
5. **Theme:** `ReaderColors` (followFill, followBar) and `hebrewStyle` are exported for the plugin's use. Today `hebrewStyle` is not exported, only `textShellTextTheme`.

## 9. Edge cases
- **Unknown line IDs** in a stale guide: skip the incipit or reveal and still render the passage.
- **Chapter with lines no passage covers:** nothing breaks. The guide is just text-ordered items.
- **Block without `start`:** no play button and never current.
- **Lecture in the index but missing from the catalog:** `playAt` returns false and the user gets "That class is not available right now" (the host's existing note).
- **Multiple guides for one chapter** (two series): chosen by the playing class's series, else the teacher's.
- **A chapter whose alignment hasn't loaded:** the phrase highlight is off and blocks still work.
- **Font scale change:** the guide reflows. Lazy lists don't keep the place automatically, so re-anchor on the first visible item via the ListController.
- **The reader opened at `?line=`:** the guide scrolls to the passage containing that line, as an initial position only.
- **Very short bodies** (landscape phone with the keyboard, or a tiny window under 360 px): use side by side, and if that is still cramped (height under 300 px), the guide pane alone, with the text reachable through the incipit tap.
- **RTL OS locale:** panes keep their own Directionality. In the side-by-side layout the Hebrew pane stays on the physical right (use `TextDirection.ltr` for the Row).

## 10. Accessibility and semantics
- **Panes:** each is a labelled region ("Text" and "Study guide"), traversed in that order.
- **Blocks:** each is one semantics container labelled with its kind and title ("Mashal: The film in the projector"), with `selected: isCurrent`, which gives `aria-selected` on web as the lines already do, and `identifier: 'study-block-<i>'`.
- **Phrases:** `selected` when their line is current.
- **Controls:** the play button, the Now playing chip ("Back to now playing") and the section and digression toggles (with `expanded`) are buttons.
- **Divider:** a slider with increase/decrease actions.
- **Pinned strip:** its body is a button "<title>, open contents"; its fold button has the tooltip "Fold section" and `expanded` semantics.
- **Contents:** the sheet or popover is a named route scope "Contents" with a "Contents" header. A section row is a button labelled with its title, hint "Show in guide", `identifier: 'study-contents-section-<s>'`; a titled row is labelled as its block is ("Mashal: The film in the projector"), `identifier: 'study-contents-block-<first block>'`. Only the marked row is `selected` (on web `aria-current="true"`: Flutter web's mapping of `selected` on a button); the dot is excluded. The pills are separate buttons after their rows, labelled with the class their text names in a guide of more than one class: "Play this section from 0:07", "Play this mashal, class 2, from 22:26". Rows, pills and the strip keep their ink wells' tap and focus in their nodes (excluding only their visible text), so a screen reader can press them and Tab reaches them. Focus opens on the marked row and returns to the invoker on close; Esc and Back close. (On web a screen reader's own cursor starts at the route's "Contents" heading, Flutter web's route focus.)
- **No live announcements** of block changes (too noisy).
- **Hit areas:** every target is at least 40 px.
- **Reduced motion:** honoured.

## 11. Test plan
**Unit tests (pure):**
- Inline Markdown: real strings from chapters 1, 9 and 10, including nested `**…*x***`, unmatched `*`, `\n\n` and literal `[ ]`.
- `BlockTimeline.currentAt`: intro, gaps holding, omitted stretches, the two-audio block, out-of-order blocks, past the end with `continuesIn`, another lecture.
- Flattening and lecture dividers.
- `guide_choice`: playing a guide series, another teacher, nothing playing with the teacher having a guide or not, index failed.
- Lenient JSON parse.
- `GuideFocus` (`guide_focus_test.dart`): each target's stretch, the intro, the overlap, no timeline; pending, old positions before landing, landing a little early, leaving it.
- Contents (`guide_contents_test.dart`): a row per section in order with `sectionStart`; only titled meshalim, stories and digressions, from their first block; same kind and title merged across other blocks and passages but not sections; another title (even `join`) its own row; untitled and other kinds skipped; no start, no pill; `rowAt`; the pill's "Class N · m:ss" and one-class forms. On the real export the rows come to chapter 6's 37 (of 48 titled blocks) and Walters' chapter 10's 31.
- Phrase→line mapping: in `data/tools` tests (TypeScript), because the export computes it.

**Widget tests** (fake playback from `app_core/testing`, an in-memory `StudyGuideSource`, a fixture trimmed from `chapter_09`):
- The options row shows the right subtitle for each availability state, and toggling persists.
- Preference on with a guide gives the stacked split at 400×800 and side by side at 1100×800. Without a guide you get the normal reader, plus the note on a lecture change.
- Every block kind renders, with titles, the question lead and digression collapse.
- Advancing the fake position moves `selected` to the next block, and the rail progress value changes.
- A play button calls `playAt(lecture, start)`, and another class's button is hollow and labelled accordingly.
- Dragging the guide pauses follow: a position change doesn't scroll and the chip appears. Tapping the chip scrolls and hides it. A play from the text also resumes follow.
- A play from the guide keeps its place: with the player's latency emulated (seeks landing late), the played block, phrase row or section title stays at the same place on every frame, the old block is never scrolled to, and no translation is placed above it; a class not yet loaded the same; the focus ends on a play from the text or a scroll by hand, and once the class leaves what was played following catches up without moving a block already in view.
- A collapsed section doesn't expand on follow, and its header shows as current.
- The divider responds to drag, double-tap reset and semantics increase.
- Follow along off means no `selected` and no scrolling.
- Phrase tap calls `revealLine`.
- Toggling the view keeps the Hebrew pane's scroll offset.
- Contents, pure (`GuideContentsView`): kind labels, nesting and pills (none without a start); the marked row `selected` with its section's dot, both moving with the notifier, none for null; row and pill taps; labels, hints and identifiers; the pill under its title at large text.
- Contents in the reader: at 400×800 the header's "Contents" and the strip's body open a bottom sheet and the strip's ⌃ folds; with a block current its row is marked and in view; a row tap closes the sheet and lands its block at 15%, pausing follow with the chip, and the marked row resumes it; a jump into a folded section (or to a folded digression) unfolds it; ▶ plays from there, resumes follow and unfolds; Follow along off marks nothing; at 1100×800 a popover, closed by Esc. A guide without sections has no "Contents"; a guide swapped while it is open closes it.
- Optional goldens: a block card set in light, paper and dark.

**Playwright** (as implemented, a closed-beta web build, `tool/ci/flutter_build.sh closed-beta build web --release`, served locally, or a debug run with `--dart-define=STUDY_BETA=true`: branch previews never have the feature. Use the repo's recipe: proxy, autoplay flag, hash route, click `flt-semantics-placeholder`. Until the site deploys the export, serve `/data/study-beta/**` from the sections repo's `data/dist/study-beta/`, with Playwright's `page.route`):
1. Open `/#/text/chapter_09`. Open Reading options and toggle "Study guide view". Assert the "Study guide" region exists.
2. Click the "Play from …" button on the 2nd block. Wait for playing. Assert the `[flt-semantics-identifier="study-block-…"]` node has `aria-selected="true"`, and so does a Hebrew line. Take a screenshot.
3. Click a later block's button and assert the selection moves.
4. Scroll the guide region with the mouse wheel. Assert "Back to now playing" appears, then click it and assert it disappears.
5. On a chapter with no guide (e.g. chapter 20), assert the normal reader and the explanatory subtitle.
6. Contents: click "Contents", assert a row "Mashal: The film in the projector", click it; assert `study-block-<i>` is in view and the sheet gone. Play a block, open Contents, assert the matching `study-contents-block-*` is `aria-current="true"`; tap another row and assert "Back to now playing". Tap a section's ▶ and assert the selection moves there. Again at 1280×800 for the popover; screenshots of both.
7. On a production deploy or a branch preview, assert that the text "Study guide view" is absent (and `tool/ci/verify_gate.sh production build/web` passes on a production build).

## 12. Build order
1. Sections repo: the study-beta export, `_headers` and its tests.
2. Host seam from the refactoring team: options contribution, layout wrapper, `playAt` and `revealLine`.
3. `packages/study_guide`: model and logic with tests, then the pane, then the split.
4. App wiring under the flag, built only for the closed-beta channel (D11 as implemented; previews never have it).
5. The Playwright check on a closed-beta web build served locally.

The list-package spike (§5) runs alongside step 3.