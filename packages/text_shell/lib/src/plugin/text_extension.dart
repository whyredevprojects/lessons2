import 'package:app_shell/lecture_library.dart' show SettingsRow;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart';

import '../text/chapter_lines.dart';
import 'chapters_action.dart';
import 'text_pref.dart';

/// What an app adds to the text shell, beside the core: a [TextLayout] (how
/// the chapter's text is arranged) or a [ReaderPlugin] (something beside
/// it). Each brings its own
/// data sources ([overrides]), preferences ([prefs]) and rows in the
/// reading options ([readingOptions]). An app passes them to
/// `textShellOverrides`; the core knows nothing of any of them.
abstract class TextShellExtension {
  const TextShellExtension();

  /// Unique among the app's extensions; the prefix of its preference keys
  /// (`<id>.<name>`).
  String get id;

  /// Its own providers' overrides (its data sources), added to the app's
  /// `ProviderScope` with the shell's.
  List<Override> get overrides => const [];

  /// Every preference it stores, so `textShellOverrides` can check that no
  /// two extensions (nor the core) share a key.
  List<TextPref<Object>> get prefs => const [];

  /// Its rows in the reading options, after the core's text size and look:
  /// the layout's first, then each plugin's, in the app's order.
  List<ReadingOption> get readingOptions => const [];

  /// Its rows in the app's Settings, for what a reader would miss if only
  /// the reading options had it. No reader need be open: a row knows no
  /// chapter, and sets a preference the reader watches.
  List<SettingsRow> get settings => const [];
}

/// How the reader arranges a chapter's text, and what the book's contents
/// show of its structure. Exactly one per app; the core's own is the plain
/// one (paragraphs of lines, no headings).
abstract class TextLayout extends TextShellExtension {
  const TextLayout();

  /// The chapter's text. Every line of [ReaderTextScope.chapter] must be
  /// placed exactly once, through [ReaderTextScope.line] (the core's line,
  /// which the reader scrolls to, highlights and plays), in the reading
  /// order of `chapterParagraphs`. Built inside the reader's single scroll
  /// view, under a right-to-left [Directionality], and rebuilt whenever the
  /// page is; it may watch its own providers (from a [Consumer]) but must
  /// lay out every line in the same frame it is built (no async gaps).
  Widget buildText(BuildContext context, ReaderTextScope scope);

  /// What the contents show of [chapter]'s structure; none by default.
  ChapterContents contentsOf(Chapter chapter) => ChapterContents.none;

  /// The widest the reader's text column (and its toolbar) grows, in
  /// logical pixels, before it is centred with margins; null for the full
  /// width (a commentary beside the main text, say). A reading column by
  /// default.
  double? get maxTextWidth => 760;
}

/// Something an app adds to the reader beside its text: a companion pane (a
/// study guide synced to the class), say, with its own data, preferences
/// and options. Zero or more per app, applied in the app's order.
abstract class ReaderPlugin extends TextShellExtension {
  const ReaderPlugin();

  /// The reader's body under its toolbar, given the body so far ([text]:
  /// the text's scroll view, as wrapped by the plugins before this one).
  /// Place [text] exactly once, keep it mounted (it carries the reader's
  /// scroll position and the lines' keys), and give it the room it should
  /// have; it is the reader's only scroll view of the text, and follow
  /// along keeps the current line in view in whatever height it gets. A
  /// change that resizes it goes through [ReaderScope.reflow]. By default,
  /// [text] unchanged.
  Widget wrapBody(BuildContext context, ReaderScope scope, Widget text) => text;

  /// Shown when the reader gets to the chapter's end, over the links to the
  /// chapters beside it (marking it done, say); null for nothing.
  Widget? chapterFoot(BuildContext context, ReaderScope scope) => null;

  /// What can be done with chapters from the contents.
  List<ChaptersAction> get contentsActions => const [];
}

/// One row in the reading options (the toolbar's "Aa").
abstract class ReadingOption {
  const ReadingOption();

  /// The row, or null when it is not offered now. Built in the options'
  /// own route: watch what it shows with [ref] (it rebuilds then). A change
  /// that reflows the text goes through [ReaderScope.reflow], so the reader
  /// keeps its place.
  Widget? build(BuildContext context, WidgetRef ref, ReaderScope scope);
}

/// The open reader's actions, for a plugin's body ([ReaderPlugin.wrapBody])
/// and an extension's options.
final class ReaderScope {
  const ReaderScope({
    required this.chapterKey,
    this.openedAt,
    required this.current,
    required this.plays,
    required this.taps,
    required this.view,
    required this.followPaused,
    required this.reflow,
    required this.revealLine,
    required this.alignLine,
    required this.pauseFollow,
    required this.resumeFollow,
    required this.playLine,
    required this.playAt,
    required this.note,
  });

  /// The chapter open in the reader.
  final String chapterKey;

  /// The line the reader was opened at (`?line=`), if any: where a pane
  /// beside the text starts too.
  final String? openedAt;

  /// The lines followed now (follow along), as the reader highlights them.
  final ValueListenable<Set<String>> current;

  /// Counts the plays the reader asks for here: a line's play button, a
  /// class chosen, [playLine] and [playAt]. A pane that pauses its own
  /// following while the reader scrolls it follows again on the next one.
  final ValueListenable<int> plays;

  /// The latest line the reader tapped in the text (its words, not its play
  /// button): a new [LineTap] on every tap, the same line again included.
  /// A tap plays nothing and doesn't move the text; it is the reader
  /// pointing at a line, for a pane beside the text to show its place
  /// there. Null before the first.
  final ValueListenable<LineTap?> taps;

  /// What the text shows now and why it last moved ([ReaderView]): updated
  /// as it scrolls, when it settles, and when its pane is resized. A pane
  /// beside the text that keeps itself in step with it acts on the reader's
  /// own scrolls ([ReaderScrollCause.user]) and ignores the rest.
  final ValueListenable<ReaderView> view;

  /// Whether follow along is held ([pauseFollow]): the text stays where it
  /// is while the class moves on.
  final ValueListenable<bool> followPaused;

  /// Runs [change] (one that reflows the text: a preference that changes
  /// the layout or the size of the text's pane) keeping the reader's place.
  final Future<void> Function(Future<void> Function() change) reflow;

  /// Shows [lineId] in the text: an explicit reveal (it scrolls even right
  /// after a scroll by hand, unless the line is already wholly in view) that
  /// briefly marks the line, as opening the reader at a line does. Follow
  /// along waits as after a scroll by hand before it moves away from it.
  /// A line not in the chapter is ignored. Plays nothing.
  final void Function(String lineId) revealLine;

  /// Scrolls the text so [lineId] sits at [alignment] of its pane (0 the
  /// top, 1 the bottom; a quarter down by default), even when it is already
  /// in view: a pane beside the text bringing it to the same place. Unlike
  /// [revealLine] it marks nothing and leaves the quiet window alone (so
  /// follow along may move on from it; [pauseFollow] holds it). [animate]:
  /// a short animation, else a jump. The move reports
  /// [ReaderScrollCause.plugin]. A line not in the chapter is ignored.
  final void Function(String lineId, {double alignment, bool animate})
  alignLine;

  /// Holds follow along ([followPaused]): until [resumeFollow], the text
  /// stays where it is while the class moves on, past the quiet window.
  /// The reader lets go by itself on any play it asks for ([plays]) and
  /// when the reader scrolls the followed line back into view.
  final VoidCallback pauseFollow;

  /// Lets follow along go on ([followPaused] false), catching up at once
  /// unless the reader has just scrolled by hand.
  final VoidCallback resumeFollow;

  /// Plays the best class from [lineId], as a tap on its play button does
  /// (with the same notes).
  final void Function(String lineId) playLine;

  /// Plays class [lectureId] from [at] (loading it when it is not the one
  /// loaded, else seeking), through the shell's playback, so it becomes the
  /// chosen class and supersedes any earlier request. It takes away the
  /// "From start of class" offer and, with follow along on, reveals where
  /// the class is at [at] in the text, as choosing a class does. False
  /// (after the reader's "not available" note) when the class is not in
  /// the catalog. Like a line tap, it does not wait for the audio.
  ///
  /// [first]: [at] is the first of the class the plugin shows on the
  /// chapter (its first block there, say), so the shell's rule for a
  /// class's first line applies: a short lead-in from the class's start
  /// (its part's on the chapter) is played, and a longer one (an intro)
  /// plays from [at] and offers the start ("From start of class") as a
  /// line tap does. `classStartAt` says where that start is, for a row of
  /// the plugin's own (`ClassStartRow`) like the text's.
  final Future<bool> Function(String lectureId, Duration at, {bool first})
  playAt;

  /// Shows [message] briefly at the foot of the reader (its own notes'
  /// place, above the player).
  final void Function(String message) note;
}

/// Why the reader's text last moved ([ReaderView.cause]), tagged where the
/// move starts.
enum ReaderScrollCause {
  /// The reader: a drag, the wheel or a trackpad, the keyboard, or anything
  /// else the reader didn't start itself.
  user,

  /// Follow along: the followed line brought into view (or found already
  /// in view once the quiet window is over).
  follow,

  /// An explicit reveal: [ReaderScope.revealLine], a class chosen or
  /// played from a moment.
  reveal,

  /// A plugin's [ReaderScope.alignLine].
  plugin,

  /// The reader keeping its place as the text reflows or its pane resizes.
  reflow,

  /// Opening at a line.
  open,
}

/// A line's extent in the text's pane, as shares of its height (0 the top,
/// 1 the bottom; beyond either when partly out of view).
typedef LineExtent = ({double top, double bottom});

/// What the reader's text shows ([ReaderScope.view]).
final class ReaderView {
  const ReaderView({
    this.cause = ReaderScrollCause.open,
    this.settled = true,
    this.order = const [],
    this.visible = const {},
    this.topLine,
    this.anchorLine,
  });

  /// Why the text last moved.
  final ReaderScrollCause cause;

  /// Whether the text is at rest (false while it scrolls).
  final bool settled;

  /// The chapter's line ids in reading order.
  final List<String> order;

  /// The lines at least partly in view, in reading order, with where each
  /// is.
  final Map<String, LineExtent> visible;

  /// The first line whose bottom is in view.
  final String? topLine;

  /// The line the reader's eye is on: the first whose top is at or below a
  /// quarter of the pane (`LineScroller.anchorAlignment`, where a line
  /// opened at goes); null past the last.
  final String? anchorLine;

  @override
  String toString() =>
      'ReaderView($cause, settled: $settled, anchor: $anchorLine)';
}

/// A line tapped in the reader's text ([ReaderScope.taps]). Compared by
/// identity, so each tap notifies, even of the same line.
final class LineTap {
  LineTap(this.lineId);

  final String lineId;

  @override
  String toString() => 'LineTap($lineId)';
}

/// What [TextLayout.buildText] lays out, and how.
final class ReaderTextScope {
  const ReaderTextScope({
    required this.chapterKey,
    required this.chapter,
    required this.fontScale,
    required this.textStyle,
    required this.line,
  });

  /// The book's text size at [fontScale] 1.
  static const baseFontSize = 21.0;

  final String chapterKey;
  final Chapter chapter;

  /// The reader's text size, relative to [baseFontSize].
  final double fontScale;

  /// The book's text at the reader's size ([fontSize]), in its typeface.
  final TextStyle textStyle;

  /// The core's widget for [line] in [style] (default [textStyle]): keyed
  /// for scrolling, with its play button, follow-along highlight and tap.
  final Widget Function(ReaderLine line, {TextStyle? style}) line;

  double get fontSize => baseFontSize * fontScale;
}

/// One entry in a chapter's contents: a [marker] (a section number, say),
/// its [title], its nesting [depth] (0 at the top) and where its text
/// starts ([lineId]; null when nothing follows it).
final class ContentsEntry {
  const ContentsEntry({
    required this.marker,
    required this.title,
    this.depth = 0,
    this.lineId,
  });

  final String marker;
  final String title;
  final int depth;
  final String? lineId;

  @override
  bool operator ==(Object other) =>
      other is ContentsEntry &&
      other.marker == marker &&
      other.title == title &&
      other.depth == depth &&
      other.lineId == lineId;

  @override
  int get hashCode => Object.hash(marker, title, depth, lineId);

  @override
  String toString() => 'ContentsEntry($marker, $title, $depth, $lineId)';
}

/// A chapter's structure as the book's contents show it
/// ([TextLayout.contentsOf]).
abstract interface class ChapterContents {
  /// No structure: the contents show the chapter's opening words.
  static const ChapterContents none = _NoContents();

  /// The entries, in document order; empty for none (no outline then).
  List<ContentsEntry> get entries;

  /// A one-line summary of the chapter; null for its opening words.
  String? get summary;

  /// The innermost entry around [lineId], or null.
  ContentsEntry? entryAt(String lineId);
}

final class _NoContents implements ChapterContents {
  const _NoContents();

  @override
  List<ContentsEntry> get entries => const [];

  @override
  String? get summary => null;

  @override
  ContentsEntry? entryAt(String lineId) => null;
}
