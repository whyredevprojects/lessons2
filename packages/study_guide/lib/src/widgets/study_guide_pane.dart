import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:text_shell/text_shell_plugin.dart' show LineClassStart, LineTap;
import 'package:ui/ui.dart' show NowPlayingChip;

import '../logic/audio_anchors.dart';
import '../logic/block_timeline.dart';
import '../logic/guide_focus.dart';
import '../logic/guide_contents.dart';
import '../logic/guide_items.dart';
import '../model/study_model.dart';
import 'block_view.dart';
import 'guide_contents_view.dart';
import 'guide_parts.dart';
import 'phrase_table.dart';

/// A class's short name for "Play class 059 from 2:14": the leading number
/// of its id, else its [ordinal] among the guide's classes, else its id.
String classShortName(String lectureId, {int? ordinal}) =>
    RegExp(r'^\d+').firstMatch(lectureId)?.group(0) ??
    ordinal?.toString() ??
    lectureId;

/// A "Start of class" row above a block: class [lecture] plays from
/// [start] seconds, as is (no intro rule: it is the class's start).
typedef GuideClassStart = ({String lecture, double start, String label});

/// A play asked for from the guide: class [lecture] from [start] seconds;
/// [asIs]: from there exactly (a "Start of class" row). Whether it plays.
typedef GuidePlay = FutureOr<bool> Function(
  String lecture,
  double start, {
  bool asIs,
});

/// The study guide of a chapter as a lazy list (the guide flattened,
/// [GuideItems]), synced to the class: the block the class is on
/// ([currentBlock]) is marked and kept in view, the phrases of the lines
/// being read ([current]) highlighted. Pure: data in, actions out.
///
/// Following: when the block changes, the list scrolls it to 15% down the
/// pane (unless it is wholly in view already). A scroll by hand pauses
/// that (the "Now playing" chip then brings it back); following resumes on
/// the chip, on a play from the text ([plays]) and when the reader scrolls
/// the block back into view. Folded sections and digressions stay folded:
/// the section's title carries the rail instead.
///
/// Phrases, blocks, sections and the overview have play buttons where the
/// guide knows where the class says them ([onPlay]). While the class is
/// saying a phrase ([said]) that phrase is highlighted.
///
/// A play from the guide keeps what was played where it is: the guide holds
/// on it (its focus, [GuideFocus]) while the class is in it ([playerAt];
/// through the wait for the seek, too), laying the list out from it so
/// nothing above it moves it, and following resumes once the class leaves
/// it (moving only if the block it is on then is out of view). A scroll by
/// hand, a play from the text, a line or contents row tapped end it.
///
/// A passage's phrases come before its blocks, so following leaves them
/// above the view: while no highlighted row of them is wholly in view, the
/// current block shows the translation of the line being read above it
/// ([NowReadingPhrases]). With [showTranslation] off there are neither:
/// the guide is its explanation alone, and turning it off or on keeps the
/// reader's place.
///
/// A line tapped in the text ([taps]) is shown here: its passage scrolls
/// to 15% down the pane (unfolding a folded section: the reader asked for
/// it), pausing following like a scroll by hand, unless it is a line being
/// read, which brings following back. A tap plays nothing.
///
/// Its contents ([GuideContentsView]: the sections and their titled
/// meshalim, stories and digressions, each with where it starts in the
/// classes) open from the header's "Contents" and from the pinned section
/// strip: a bottom sheet on a phone, a popover at the pane's top on a wide
/// screen. A row tapped is shown in the guide (unfolded: the reader asked
/// for it), pausing following unless it is the row the class is on, which
/// brings following back; its play button plays from there.
///
/// Kept in step with the text (when its owner links them): the owner moves
/// the guide to a passage of the text ([StudyGuidePaneState.showTogether]),
/// which pauses following like a scroll by hand, and reads the passage at
/// its anchor ([StudyGuidePaneState.anchorItem]). Following resumed here,
/// however (the chip, the block scrolled back into view, a play, the marked
/// contents row, a line being read tapped, another guide), is told to
/// [onFollowResumed], and a contents row shown to [onJumped].
///
/// The list is a `ScrollablePositionedList`: it lays out from the item it
/// is sent to, so a jump to any item lands exactly, whatever the heights
/// of the items before it (not yet measured), and it reports which items
/// are in view and where.
class StudyGuidePane extends StatefulWidget {
  const StudyGuidePane({
    super.key,
    required this.guide,
    required this.current,
    required this.plays,
    this.taps,
    required this.progress,
    required this.onPlay,
    required this.onReveal,
    required this.onOpenChapter,
    this.said,
    this.teacher,
    this.notices = const [],
    this.lectures = const [],
    this.playing,
    this.currentBlock,
    this.continuesIn,
    this.lineText = const {},
    this.lectureTitle,
    this.previous,
    this.next,
    this.fontScale = 1,
    this.initialLine,
    this.showTranslation = true,
    this.onFollowResumed,
    this.onJumped,
    this.classStarts = const {},
    this.playerAt,
    this.timelineOf,
  });

  final StudyGuide guide;

  /// The lines being read (the reader's follow along).
  final ValueListenable<Set<String>> current;

  /// Notifies on each play the reader asks for: following resumes.
  final Listenable plays;

  /// The lines the reader taps in the text: each is shown in the guide.
  final ValueListenable<LineTap?>? taps;

  /// How far the class is through [currentBlock] (its rail).
  final ValueListenable<double?> progress;

  /// A play button (a block's, a phrase's, a section's, the overview's, a
  /// "Start of class" row's): class [lecture] from [start] seconds.
  final GuidePlay onPlay;

  /// The "Start of class" rows, by the block they stand above: a class's
  /// first block here when the class talks well before it (the text's
  /// row above a class's first line).
  final Map<int, GuideClassStart> classStarts;

  /// The class in the player and where it is, in seconds (null while that
  /// isn't known yet: loading, or a seek on its way). Without it a play
  /// from the guide resumes following instead of holding on what was
  /// played.
  final ValueListenable<(String?, double?)>? playerAt;

  /// A class's blocks in the guide, by time: how long a play from the guide
  /// holds on what was played ([focusOf]).
  final BlockTimeline Function(String lecture)? timelineOf;

  /// The phrases the class is saying now (null for none).
  final ValueListenable<PhrasesSaid?>? said;

  /// Shows a line in the text (a phrase or a passage's incipit tapped).
  final ValueChanged<String> onReveal;
  final ValueChanged<String> onOpenChapter;

  final String? teacher;

  /// What the header says of where the guide comes from ([guideNotices]).
  final List<String> notices;

  /// The guide's classes in class order (its lecture dividers' numbers).
  final List<String> lectures;

  /// The class in the player, when the guide is written from it: other
  /// classes' blocks get a hollow button. Null when none of them plays.
  final String? playing;

  /// The block the class is on (an index into the guide's blocks), or null.
  final int? currentBlock;

  /// Where the class reads on, once past its last block here.
  final ChapterLink? continuesIn;

  /// The chapter's line text by id (incipits; lines it lacks are unknown).
  final Map<String, String> lineText;

  /// A class's title for its divider.
  final String? Function(String lectureId)? lectureTitle;
  final ChapterLink? previous;
  final ChapterLink? next;
  final double fontScale;

  /// The line the reader opened at: where the guide starts when no block
  /// is current.
  final String? initialLine;

  /// Whether passages show their translation (their phrase tables, and the
  /// line being read's phrases above the current block).
  final bool showTranslation;

  /// Following resumed here, whatever resumed it (after the frame).
  final VoidCallback? onFollowResumed;

  /// A contents row was shown in the guide: the item it went to.
  final ValueChanged<int>? onJumped;

  @override
  State<StudyGuidePane> createState() => StudyGuidePaneState();
}

class StudyGuidePaneState extends State<StudyGuidePane> {
  static const _followAlignment = 0.15;

  /// An item taller than the view counts as in view while its top is
  /// within this share of the view from the top.
  static const _tallTopWithin = 0.4;

  /// The widest the guide's column grows; a wider pane centres it.
  static const maxContentWidth = 680.0;

  /// Room at the end for a scrollbar drawn over the list (on the web and
  /// desktops), so it doesn't sit on the cards' borders.
  static double get scrollbarGutter =>
      kIsWeb ||
          switch (defaultTargetPlatform) {
            TargetPlatform.linux ||
            TargetPlatform.macOS ||
            TargetPlatform.windows => true,
            _ => false,
          }
      ? 8
      : 0;
  static const _followDuration = Duration(milliseconds: 350);

  /// How long a move to keep in step with the text takes.
  static const _togetherDuration = Duration(milliseconds: 300);

  /// Narrower than this (the window), the contents open as a bottom sheet
  /// (the reader's "Aa" rule).
  static const contentsSheetBelowWidth = 600.0;

  final _scroller = ItemScrollController();
  final _positions = ItemPositionsListener.create();

  final _collapsedSections = <int>{};
  final _foldedDigressions = <int>{};

  /// Passages whose translation is toggled from its default (open, but
  /// folded where no recording covers the passage).
  final _toggledTranslations = <(int, int)>{};
  bool _overviewOpen = false;

  late GuideItems _items;

  /// Each item's section (null for the header, the footer and anything
  /// before the first section).
  late List<int?> _sectionOf;
  late Map<int, int> _sectionTitle;

  /// Each passage's phrases item, by (section, passage).
  late Map<(int, int), int> _phrasesItem;

  /// The block showing the translation of the line being read above it
  /// ([NowReadingPhrases]): the current block, unless a highlighted row of
  /// its passage's phrases is in view. Kept where it is while following
  /// is paused, so the list doesn't change height under the reader.
  int? _echoBlock;

  /// The phrase rows built now, by (section, passage, phrase), to tell
  /// whether a highlighted row is in view (the list may build an item
  /// twice while it scrolls); the list's and the pinned strip's keys.
  final _rows = <(int, int, int), Set<BuildContext>>{};
  final _listKey = GlobalKey();
  final _stripKey = GlobalKey();
  bool _echoScheduled = false;

  /// What [StudyGuidePane.said] says of each passage, by (section,
  /// passage): its phrases' highlight and replay buttons listen to their
  /// own passage only.
  final _saidIn = <(int, int), ValueNotifier<Set<int>>>{};

  /// What a play from the guide holds on, while the class is in it.
  GuideFocus? _focus;

  /// While a play from the guide is asked for: the plays it makes are its
  /// own, not the text's.
  bool _ownPlay = false;

  /// A focus the player never lands in ends after this long without news
  /// of a seek on its way.
  Timer? _landing;
  static const _landingWithin = Duration(seconds: 5);

  /// Plays from the guide so far (a play's result is for the latest only).
  int _plays = 0;

  /// Where the list starts (set before its first build).
  int _initialItem = 0;
  double _initialAlignment = 0;

  bool _paused = false;

  late GuideContents _contents;

  /// [StudyGuidePane.currentBlock] for the open contents' marker, and a
  /// count bumped when anything else they show changes (both set after the
  /// frame: the sheet is another route).
  final _currentBlockNote = ValueNotifier<int?>(null);
  final _contentsRevision = ValueNotifier<int>(0);
  final _contentsMenu = MenuController();

  /// The contents' bottom sheet while it is open.
  ModalRoute<void>? _contentsSheet;

  /// What had focus when the popover opened (it gets it back).
  FocusNode? _contentsInvoker;

  /// The popover's anchor's height: under the pinned strip.
  double _anchorTop = 0;

  /// Whether the current block is below the view (the chip's arrow).
  bool _below = true;

  /// The section whose title is pinned at the top, or null.
  int? _strip;

  /// The pane's width, for the phrases' columns.
  double _width = 0;

  Set<String>? _knownLines;

  /// Whether following is paused by a scroll by hand (for tests).
  bool get isFollowPaused => _paused;

  /// Whether a play from the guide holds it on what was played (for tests).
  bool get hasFocus => _focus != null;

  /// The item the guide holds on (for tests).
  int? get focusItem => _focusItem;

  int? get _focusItem => switch (_focus?.target) {
    null => null,
    final FocusTarget t => _itemOf(t),
  };

  int? _itemOf(FocusTarget target) => switch (target) {
    BlockFocus(:final block) => _items.itemOfBlock(block),
    PhraseFocus(:final section, :final passage) =>
      _phrasesItem[(section, passage)],
    SectionFocus(:final section) => _sectionTitle[section],
    OverviewFocus() => 0,
  };

  /// Where item [item]'s top is, as a share of the view, or null when it
  /// isn't laid out (for tests).
  double? topOf(int item) => _positionOf(item)?.itemLeadingEdge;

  /// The items, as the list shows them (for tests).
  GuideItems get items => _items;

  /// The guide's contents (for tests).
  GuideContents get contents => _contents;

  /// The item at the guide's anchor, 15% down the pane (where following
  /// puts a block): the one spanning it, else the last above it, else the
  /// first in view. Null before the list is laid out.
  int? get anchorItem {
    ItemPosition? above;
    for (final p in _positions.itemPositions.value) {
      if (p.itemLeadingEdge <= _followAlignment + 0.001) {
        if (p.itemTrailingEdge > _followAlignment) return p.index;
        if (above == null || p.index > above.index) above = p;
      }
    }
    return above?.index ?? _firstVisible()?.index;
  }

  /// Keeps the guide in step with the text: brings [item] (a passage's
  /// header, or a folded section's title) 15% down the pane, over 300 ms
  /// (a jump under reduced motion), unless it or its passage's first block
  /// is wholly in view already. Never unfolds. With the current block then
  /// out of view, following pauses as after a scroll by hand. Whether it
  /// moved.
  Future<bool> showTogether(int item) async {
    if (!_ready || item < 0 || item >= _items.items.length) return false;
    if (_togetherInView(item)) return false;
    _endFocus(follow: false);
    await _show(item, duration: _togetherDuration);
    if (!mounted) return false;
    // Where it landed, once the list is laid out there (never in a scroll
    // end's handler: a long move's outgoing list reports its old place).
    final landed = Completer<bool>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return landed.complete(false);
      final current = _currentItem;
      if (current != null && !_paused && !_isVisible(current)) {
        setState(() => _paused = true);
      }
      _onPositions();
      landed.complete(true);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
    return landed.future;
  }

  /// Following resumes, and catches up (the owner's chip, say).
  void resumeFollowing() {
    _endFocus(follow: false);
    _resume();
  }

  /// Whether [item], or the first block of the passage it heads, is
  /// wholly in view.
  bool _togetherInView(int item) {
    if (_isVisible(item)) return true;
    final items = _items.items;
    for (var j = item + 1; j < items.length; j++) {
      switch (items[j]) {
        case BlockItem():
          return _isVisible(j);
        case PassageHeaderItem() || SectionTitleItem() || GuideFooterItem():
          return false;
        default:
      }
    }
    return false;
  }

  /// The first item in view and its top, as a share of the view (for
  /// tests).
  (int, double)? get firstInView => switch (_firstVisible()) {
    final p? => (p.index, p.itemLeadingEdge),
    null => null,
  };

  @override
  void initState() {
    super.initState();
    _rebuildItems();
    _contents = GuideContents.of(widget.guide, widget.lectures);
    _currentBlockNote.value = widget.currentBlock;
    _setInitialPlace();
    widget.plays.addListener(_onPlays);
    widget.taps?.addListener(_onTap);
    widget.current.addListener(_onCurrentLines);
    widget.said?.addListener(_onSaid);
    widget.playerAt?.addListener(_onPlayerAt);
    _positions.itemPositions.addListener(_onPositions);
  }

  @override
  void didUpdateWidget(StudyGuidePane old) {
    super.didUpdateWidget(old);
    if (old.plays != widget.plays) {
      old.plays.removeListener(_onPlays);
      widget.plays.addListener(_onPlays);
    }
    if (old.playerAt != widget.playerAt) {
      old.playerAt?.removeListener(_onPlayerAt);
      widget.playerAt?.addListener(_onPlayerAt);
    }
    if (old.taps != widget.taps) {
      old.taps?.removeListener(_onTap);
      widget.taps?.addListener(_onTap);
    }
    if (old.current != widget.current) {
      old.current.removeListener(_onCurrentLines);
      widget.current.addListener(_onCurrentLines);
    }
    if (old.said != widget.said) {
      old.said?.removeListener(_onSaid);
      widget.said?.addListener(_onSaid);
      _updateSaid();
    }
    if (old.lineText != widget.lineText) _knownLines = null;
    if (old.guide != widget.guide ||
        !listEquals(old.lectures, widget.lectures)) {
      _contents = GuideContents.of(widget.guide, widget.lectures);
    }
    // After this frame: the sheet is another route, not built under this.
    _afterLayout(_syncContents);
    if (old.guide != widget.guide) {
      // Its rows are the old guide's.
      _afterLayout(_closeContents);
      _collapsedSections.clear();
      _foldedDigressions.clear();
      _toggledTranslations.clear();
      _paused = false;
      _focus = null;
      _landing?.cancel();
      _resumed();
      // Of the old guide: its pinned section may not be in this one.
      _strip = null;
      _below = true;
      _overviewOpen = false;
      _echoBlock = null;
      for (final n in _saidIn.values) {
        n.dispose();
      }
      _saidIn.clear();
      _rebuildItems();
      _afterLayout(() => _jumpTo(_currentItem ?? 0, _followAlignment));
      return;
    }
    if (old.showTranslation != widget.showTranslation) {
      _translationShownChanged();
    } else if (!listEquals(old.lectures, widget.lectures)) {
      _rebuildItems();
    }
    if (old.fontScale != widget.fontScale) _reanchor();
    if (old.currentBlock != widget.currentBlock) {
      _afterLayout(() {
        _onPositions();
        _follow();
      });
    }
  }

  @override
  void dispose() {
    widget.plays.removeListener(_onPlays);
    widget.taps?.removeListener(_onTap);
    widget.current.removeListener(_onCurrentLines);
    widget.said?.removeListener(_onSaid);
    widget.playerAt?.removeListener(_onPlayerAt);
    _landing?.cancel();
    _positions.itemPositions.removeListener(_onPositions);
    for (final n in _saidIn.values) {
      n.dispose();
    }
    final sheet = _contentsSheet;
    if (sheet != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (sheet.isActive) sheet.navigator?.removeRoute(sheet);
      });
    }
    _currentBlockNote.dispose();
    _contentsRevision.dispose();
    super.dispose();
  }

  /// Passage [passage] of section [section]'s phrases being said, by index.
  ValueListenable<Set<int>> _saidOf(int section, int passage) =>
      _saidIn.putIfAbsent(
        (section, passage),
        () => ValueNotifier(
          widget.said?.value?.inPassage(section, passage) ?? const {},
        ),
      );

  void _updateSaid() {
    final said = widget.said?.value;
    for (final MapEntry(key: (s, p), value: n) in _saidIn.entries) {
      final now = said?.inPassage(s, p) ?? const <int>{};
      if (!setEquals(now, n.value)) n.value = now;
    }
  }

  /// The phrases said changed: their passages' rows, and the translation
  /// above the block.
  void _onSaid() {
    _updateSaid();
    _scheduleEcho();
  }

  /// Runs [f] once this frame is laid out (asking for one: nothing else
  /// may).
  void _afterLayout(VoidCallback f) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) f();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _rebuildItems() {
    _items = GuideItems(
      widget.guide,
      lectures: widget.lectures,
      collapsed: _collapsedSections,
      phrases: widget.showTranslation,
    );
    _sectionOf = [];
    _sectionTitle = {};
    _phrasesItem = {};
    int? section;
    for (final (i, item) in _items.items.indexed) {
      switch (item) {
        case SectionTitleItem(section: final s):
          section = s;
          _sectionTitle[s] = i;
        case PhrasesItem(section: final s, :final passage):
          _phrasesItem[(s, passage)] = i;
        case GuideFooterItem():
          section = null;
        default:
      }
      _sectionOf.add(section);
    }
    // What the guide held on is gone (its phrases hidden): it holds no more.
    if (_focus != null && _focusItem == null) {
      _focus = null;
      _landing?.cancel();
    }
  }

  /// The phrase tables came or went: the items are rebuilt, and the list
  /// put back where it was (the item at its top, at the same place; a
  /// phrase table gone, its passage's header at the top).
  void _translationShownChanged() {
    final old = _items.items;
    final first = _firstVisible();
    _echoBlock = null;
    _rebuildItems();
    _scheduleEcho();
    if (first == null) return;
    // The items other than phrase tables are the same, in the same order.
    var kept = 0;
    for (var i = 0; i < first.index; i++) {
      if (old[i] is! PhrasesItem) kept++;
    }
    final wasPhrases = old[first.index] is PhrasesItem;
    final target = wasPhrases ? kept - 1 : kept;
    var n = -1;
    for (final (i, item) in _items.items.indexed) {
      if (item is PhrasesItem) continue;
      if (++n == target) {
        _afterLayout(() => _jumpTo(i, wasPhrases ? 0 : first.itemLeadingEdge));
        return;
      }
    }
  }

  /// The list opens at the current block, else at the passage of the line
  /// the reader opened at, else at the top.
  void _setInitialPlace() {
    final start =
        _currentItem ??
        switch (widget.initialLine) {
          final line? => _items.itemOfLine(line),
          null => null,
        };
    if (start != null) {
      _initialItem = start;
      _initialAlignment = _followAlignment;
    }
  }

  int? get _currentItem => switch (widget.currentBlock) {
    final b? => _items.itemOfBlock(b),
    null => null,
  };

  /// The current block's item, when it is shown as a block (not folded
  /// into its section's title).
  BlockItem? get _currentBlockItem => switch (_currentItem) {
    final i? => switch (_items.items[i]) {
      final BlockItem b => b,
      _ => null,
    },
    null => null,
  };

  /// Whether a phrase row of the current block's passage that is on a
  /// line being read is wholly in view, under the pinned strip (half of one
  /// under the strip still gets the block its own).
  bool _currentRowInView() {
    final b = _currentBlockItem;
    if (b == null) return false;
    final phrases =
        widget.guide.sections[b.section].passages[b.passage].phraseList;
    final said = widget.said?.value?.inPassage(b.section, b.passage);
    final rows = highlightedPhrases(
      phrases,
      widget.current.value,
      said ?? const {},
    );
    return _anyRowInView([for (final i in rows) (b.section, b.passage, i)]);
  }

  /// Whether any of [rows] is built and wholly in view, under the pinned
  /// strip.
  bool _anyRowInView(Iterable<(int, int, int)> rows) {
    final list = _listKey.currentContext?.findRenderObject();
    if (list is! RenderBox || !list.hasSize) return false;
    var top = list.localToGlobal(Offset.zero).dy;
    final bottom = top + list.size.height;
    final strip = _stripKey.currentContext?.findRenderObject();
    if (strip is RenderBox && strip.hasSize) {
      top = strip.localToGlobal(Offset(0, strip.size.height)).dy;
    }
    for (final key in rows) {
      for (final context in _rows[key] ?? const {}) {
        final row = context.findRenderObject();
        if (row is! RenderBox || !row.attached || !row.hasSize) continue;
        final rowTop = row.localToGlobal(Offset.zero).dy;
        final rowBottom = rowTop + row.size.height;
        if (rowTop < top - 2) continue;
        if (rowBottom <= bottom + 2) return true;
      }
    }
    return false;
  }

  /// The lines being read changed: their rows may be in view or not.
  void _onCurrentLines() => _scheduleEcho();

  /// Places the translation of the line being read ([_echoBlock]) once
  /// this frame is laid out (it measures the rows), unless following is
  /// paused or the guide holds on what was played (it stays where it is,
  /// so nothing changes height under the reader).
  void _scheduleEcho() {
    if (_echoScheduled) return;
    _echoScheduled = true;
    _afterLayout(() {
      _echoScheduled = false;
      if (_paused || _focus != null) return;
      final b = _currentBlockItem;
      final echo = !widget.showTranslation || b == null || _currentRowInView()
          ? null
          : widget.currentBlock;
      if (echo != _echoBlock) setState(() => _echoBlock = echo);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Whether passage [passage] of section [section] shows its translation
  /// (open by default, folded where no recording covers the passage).
  bool _translationOpen(int section, int passage) =>
      (widget.guide.sections[section].passages[passage].skip !=
          StudyGuidePassageSkipReason.noRecording) !=
      _toggledTranslations.contains((section, passage));

  bool get _ready => mounted && _scroller.isAttached;

  ItemPosition? _positionOf(int i) {
    for (final p in _positions.itemPositions.value) {
      if (p.index == i) return p;
    }
    return null;
  }

  /// Whether item [i] is wholly in view (one taller than the view: its top
  /// is in the upper part of the view, where following would put it, so
  /// most of what shows is the item).
  bool _isVisible(int i) {
    final p = _positionOf(i);
    if (p == null) return false;
    const slack = 0.002;
    if (p.itemTrailingEdge - p.itemLeadingEdge > 1) {
      return p.itemLeadingEdge >= -slack && p.itemLeadingEdge <= _tallTopWithin;
    }
    return p.itemLeadingEdge >= -slack && p.itemTrailingEdge <= 1 + slack;
  }

  /// Puts item [i]'s top at [alignment] of the pane, checking where it
  /// landed a frame later: a jump that changes the item the list lays out
  /// from can keep the old layout's offsets for the items after it (the
  /// list's own children, reused) and land wherever correcting them
  /// takes it, far off after a long section folded. Jumped once more,
  /// now from that item, it lands exactly.
  void _jumpTo(int i, double alignment) {
    if (!_ready) return;
    _scroller.jumpTo(index: i, alignment: alignment);
    _afterLayout(() {
      final p = _positionOf(i);
      if (_ready &&
          (p == null || (p.itemLeadingEdge - alignment).abs() > 0.01)) {
        _scroller.jumpTo(index: i, alignment: alignment);
      }
    });
  }

  /// Scrolls item [i]'s top to 15% down the pane over [duration] (a jump
  /// under reduced motion); done once it is there.
  Future<void> _show(int i, {Duration duration = _followDuration}) async {
    if (!_ready) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _jumpTo(i, _followAlignment);
    } else {
      // One scroll there at a time (two asked for in a frame overshoot).
      if (_showing == i) return;
      _showing = i;
      await _scroller
          .scrollTo(
            index: i,
            alignment: _followAlignment,
            duration: duration,
            curve: Curves.easeInOut,
          )
          // Where it landed: whether its line's phrases are in view.
          .then((_) {
            if (_showing == i) _showing = null;
            if (mounted) _scheduleEcho();
          });
    }
  }

  /// The item a scroll ([_show]) is on its way to.
  int? _showing;

  /// Brings the current block into view, unless following is paused, the
  /// guide holds on what was played, or the block is already in view.
  void _follow() {
    final i = _currentItem;
    if (_paused || _focus != null || i == null || !_ready || _isVisible(i)) {
      return;
    }
    _show(i);
  }

  /// A play asked for here or in the text: the text's (a line's play, a
  /// class chosen) ends the guide's hold and resumes following.
  void _onPlays() {
    if (_ownPlay) return;
    _endFocus(follow: false);
    _resume();
  }

  /// A play from the guide of [target]: class [lecture] from [start]
  /// seconds (its audio ending at [end]). The guide holds on it, where it
  /// is ([pinAt]: or shown there), while the class is in it
  /// ([GuideFocus]). Without the player's position ([StudyGuidePane.
  /// playerAt]) following resumes instead.
  void _playFrom(
    FocusTarget target,
    String lecture,
    double start, {
    double? end,
    bool asIs = false,
    double? pinAt,
  }) {
    if (widget.playerAt == null) {
      _resume();
      widget.onPlay(lecture, start, asIs: asIs);
      return;
    }
    // Shown at [pinAt] (a contents row played). Otherwise the list stays
    // as it is: nothing above what was played changes height while the
    // guide holds on it (no following, the line being read's translation
    // kept where it is).
    final i = _itemOf(target);
    if (i != null && pinAt != null && _ready) _jumpTo(i, pinAt);
    final wasPaused = _paused;
    final play = ++_plays;
    final timeline = widget.timelineOf?.call(lecture);
    setState(() {
      _focus = focusOf(
        target,
        lecture: lecture,
        start: start,
        end: end,
        timeline: timeline,
      );
      _paused = false;
    });
    _resumed();
    _armLanding();
    final FutureOr<bool> played;
    _ownPlay = true;
    try {
      played = widget.onPlay(lecture, start, asIs: asIs);
    } finally {
      _ownPlay = false;
    }
    void done(bool ok) {
      // Played, or another play since.
      if (ok || !mounted || play != _plays) return;
      // Not played: the guide as it was.
      _landing?.cancel();
      setState(() {
        _focus = null;
        _paused = wasPaused && _currentItem != null;
      });
    }

    if (played is Future<bool>) {
      played.then(done);
    } else {
      done(played);
    }
    // The player may already be there (a replay within it).
    _onPlayerAt();
  }

  /// A focus not landed in yet ends if no news of the player comes for a
  /// while (a seek that failed, the player sent elsewhere).
  void _armLanding() {
    _landing?.cancel();
    _landing = Timer(_landingWithin, () {
      if (mounted && _focus?.landed == false) _endFocus();
    });
  }

  /// The player moved: the focus lands, holds, or is over.
  void _onPlayerAt() {
    final focus = _focus;
    final at = widget.playerAt;
    if (focus == null || at == null || !mounted) return;
    final (lecture, seconds) = at.value;
    if (seconds == null) {
      if (!focus.landed) _armLanding();
      return;
    }
    final next = focus.at(lecture, seconds);
    if (next == null) {
      _endFocus();
    } else if (!identical(next, focus)) {
      _focus = next;
      if (next.landed) _landing?.cancel();
    }
  }

  /// The guide holds no more on what was played: the translation of the
  /// line being read comes back, and, with [follow], following catches up
  /// (moving only if the current block is out of view).
  void _endFocus({bool follow = true}) {
    _landing?.cancel();
    _landing = null;
    if (_focus == null || !mounted) return;
    setState(() => _focus = null);
    _afterLayout(() {
      _scheduleEcho();
      if (follow) _follow();
      _onPositions();
    });
  }

  /// Following was resumed (every way it is goes through here): its owner
  /// hears of it once this frame is done.
  void _resumed() {
    if (_resumeNoted || widget.onFollowResumed == null) return;
    _resumeNoted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resumeNoted = false;
      if (mounted && !_paused) widget.onFollowResumed?.call();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  bool _resumeNoted = false;

  /// Following resumes, and catches up.
  void _resume() {
    if (!mounted) return;
    if (_paused) setState(() => _paused = false);
    _resumed();
    _afterLayout(() {
      _follow();
      _onPositions();
    });
  }

  /// A line tapped in the text: its passage is shown (a folded section
  /// unfolded first). Following pauses there, as after a scroll by hand,
  /// unless the line is one being read: then following comes back.
  void _onTap() {
    final line = widget.taps?.value?.lineId;
    if (!mounted || line == null) return;
    _endFocus(follow: false);
    var i = _items.itemOfLine(line);
    if (i == null) return;
    final section = _sectionOf[i];
    if (section != null && _collapsedSections.contains(section)) {
      setState(() {
        _collapsedSections.remove(section);
        _rebuildItems();
      });
      i = _items.itemOfLine(line);
      if (i == null) return;
    }
    if (widget.current.value.contains(line)) {
      _resume();
      return;
    }
    final target = i;
    _afterLayout(() async {
      // Paused once there: a long scroll's list swap ends with the old
      // list's place, where the block may still be in view.
      if (!_isVisible(target)) await _show(target);
      if (!mounted) return;
      if (_currentItem != null) setState(() => _paused = true);
      _afterLayout(_onPositions);
    });
  }

  /// Keeps the first item in view where it was when the guide reflows (the
  /// text size changed).
  void _reanchor() {
    final focus = switch (_focusItem) {
      final i? => _positionOf(i),
      null => null,
    };
    final first = focus ?? _firstVisible();
    if (first == null) return;
    _afterLayout(() => _jumpTo(first.index, first.itemLeadingEdge));
  }

  ItemPosition? _firstVisible() {
    ItemPosition? first;
    for (final p in _positions.itemPositions.value) {
      if (p.itemTrailingEdge <= 0) continue;
      if (first == null || p.index < first.index) first = p;
    }
    return first;
  }

  bool _onScroll(ScrollNotification n) {
    if (n is UserScrollNotification && n.direction != ScrollDirection.idle) {
      _endFocus(follow: false);
      if (_currentItem != null && !_paused) setState(() => _paused = true);
    }
    if (n is ScrollEndNotification && !_paused) _scheduleEcho();
    if (n is ScrollEndNotification && _paused) {
      // Scrolled back to the block: following again (once the positions
      // are those of where the scroll stopped).
      _afterLayout(() {
        final current = _currentItem;
        if (_paused && current != null && _isVisible(current)) {
          setState(() => _paused = false);
          _onPositions();
          _resumed();
        }
      });
    }
    return false;
  }

  /// The items in view changed: the pinned section and the chip's arrow.
  void _onPositions() {
    final first = _firstVisible();
    int? strip;
    if (first != null && first.index < _sectionOf.length) {
      final s = _sectionOf[first.index];
      final title = s == null ? null : _sectionTitle[s];
      if (s != null &&
          title != null &&
          (title < first.index ||
              (title == first.index && first.itemLeadingEdge < 0))) {
        strip = s;
      }
    }
    var below = _below;
    final current = _currentItem;
    if (current != null) {
      final p = _positionOf(current);
      below = p != null ? p.itemLeadingEdge > 0 : current > (first?.index ?? 0);
    }
    if (strip != _strip || below != _below) {
      setState(() {
        _strip = strip;
        _below = below;
      });
    }
    _scheduleEcho();
  }

  void _toggleSection(int section, {bool fromStrip = false}) {
    setState(() {
      if (!_collapsedSections.remove(section)) _collapsedSections.add(section);
      _rebuildItems();
    });
    final title = _sectionTitle[section];
    if (fromStrip && title != null) _afterLayout(() => _jumpTo(title, 0));
  }

  /// What the open contents show changed: the marker, the play buttons.
  void _syncContents() {
    _currentBlockNote.value = widget.currentBlock;
    if (_contentsSheet != null || _contentsMenu.isOpen) {
      _contentsRevision.value++;
    }
  }

  /// Opens the contents: a bottom sheet on a phone, else the popover.
  void _openContents() {
    if (_contents.isEmpty) return;
    _currentBlockNote.value = widget.currentBlock;
    final window = MediaQuery.sizeOf(context);
    if (window.width < contentsSheetBelowWidth) {
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        showDragHandle: true,
        isScrollControlled: true,
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: window.height * 0.85,
        ),
        builder: (sheet) {
          _contentsSheet = ModalRoute.of(sheet);
          return ListenableBuilder(
            listenable: _contentsRevision,
            builder: (_, _) => _contentsView(),
          );
        },
      ).whenComplete(() => _contentsSheet = null);
      return;
    }
    if (_contentsMenu.isOpen) {
      _contentsMenu.close();
      return;
    }
    _contentsInvoker = FocusManager.instance.primaryFocus;
    final strip = _stripKey.currentContext?.findRenderObject();
    final top = strip is RenderBox && strip.hasSize
        ? strip.size.height - SectionStripFade.height
        : 0.0;
    setState(() => _anchorTop = top);
    _contentsMenu.open();
  }

  void _closeContents() {
    if (_contentsMenu.isOpen) _contentsMenu.close();
    final sheet = _contentsSheet;
    _contentsSheet = null;
    if (sheet != null && sheet.isActive) {
      if (sheet.isCurrent) {
        sheet.navigator?.pop();
      } else {
        sheet.navigator?.removeRoute(sheet);
      }
    }
  }

  Widget _contentsView({bool popover = false}) => GuideContentsView(
    contents: _contents,
    current: _currentBlockNote,
    openAt: _strip,
    onJump: _goTo,
    playOf: (row) => switch (_playOf(_contents.startOf(row), _rowTarget(row))) {
      final play? => BlockPlay(
        start: play.start,
        otherClass: play.otherClass,
        onPressed: () => _goTo(row, play: play),
      ),
      null => null,
    },
    onClose: popover ? _closeContents : null,
  );

  /// What a contents row stands for in the guide: its titled block, else
  /// its section's title.
  FocusTarget _rowTarget(GuideContentsRow row) =>
      switch (_contents.entryOf(row)) {
        final e? => BlockFocus(e.firstBlock),
        null => SectionFocus(row.section),
      };

  /// A row of the contents tapped ([play]: its play button): the contents
  /// close and the row's section (and a folded digression of it) unfolds.
  /// Tapped, the row is shown in the guide, and following pauses, unless
  /// it is the row the class is on: then following resumes on the block.
  /// Played, it is shown at once and the guide holds on it while the class
  /// is in it (a play from the guide).
  void _goTo(GuideContentsRow row, {BlockPlay? play}) {
    _closeContents();
    if (!mounted) return;
    if (play == null) _endFocus(follow: false);
    final entry = _contents.entryOf(row);
    final current = widget.currentBlock;
    final isMarked = current != null && _contents.rowAt(current) == row;
    setState(() {
      if (_collapsedSections.remove(row.section)) _rebuildItems();
      if (entry != null) _foldedDigressions.removeAll(entry.blocks);
      if (play == null && current != null && !isMarked) _paused = true;
    });
    if (play != null) {
      final audio = _contents.startOf(row);
      final start = audio?.start;
      if (audio == null || start == null) return;
      // Shown there at once (the jump lays the list out from it).
      _playFrom(
        _rowTarget(row),
        audio.lecture,
        start,
        end: audio.end,
        pinAt: entry == null ? 0.0 : _followAlignment,
      );
      return;
    }
    _afterLayout(() {
      if (isMarked) {
        setState(() => _paused = false);
        _resumed();
        final i = _currentItem;
        if (i != null && !_isVisible(i)) _jumpTo(i, _followAlignment);
        if (i != null) widget.onJumped?.call(i);
      } else {
        final target = entry == null
            ? _sectionTitle[row.section]
            : _items.itemOfBlock(entry.firstBlock);
        if (target != null) {
          _jumpTo(target, entry == null ? 0 : _followAlignment);
          widget.onJumped?.call(target);
        }
      }
      _afterLayout(_onPositions);
    });
  }

  /// The play button for [audio], or null without its start: hollow for
  /// a class other than the one playing.
  BlockPlay? _playOf(StudyGuideAudio? audio, FocusTarget target) {
    final start = audio?.start;
    if (audio == null || start == null) return null;
    return BlockPlay(
      start: start,
      onPressed: () => _playFrom(target, audio.lecture, start, end: audio.end),
      otherClass: widget.playing != null && audio.lecture != widget.playing
          ? classShortName(audio.lecture, ordinal: _ordinalOf(audio.lecture))
          : null,
    );
  }

  /// The guide's classes' numbers ("Class 2"), in class order.
  int _ordinalOf(String lecture) {
    final i = widget.lectures.indexOf(lecture);
    return i >= 0 ? i + 1 : widget.lectures.length + 1;
  }

  bool get _twoColumns =>
      _width.clamp(0, maxContentWidth) >= PhraseTable.twoColumnsFrom;

  Set<String> get _known => _knownLines ??= widget.lineText.keys.toSet();

  String? _firstKnown(List<String> lines) =>
      lines.where(widget.lineText.containsKey).firstOrNull;

  Widget _item(BuildContext context, int i) {
    final guide = widget.guide;
    final current = _currentItem;
    final isCurrent = i == current;
    final scale = widget.fontScale;
    final item = _items.items[i];
    return switch (item) {
      GuideHeaderItem() => GuideHeader(
        guide: guide,
        teacher: widget.teacher,
        notices: widget.notices,
        fontScale: scale,
        compact: _width < 600,
        onContents: _contents.isEmpty ? null : _openContents,
        overviewOpen: _overviewOpen,
        onOverview: () => setState(() => _overviewOpen = !_overviewOpen),
        overviewPlays: [
          for (final a in guide.overviewAudios)
            if (_playOf(a, const OverviewFocus()) case final play?)
              (play: play, ordinal: _ordinalOf(a.lecture), lecture: a.lecture),
        ],
      ),
      SectionTitleItem(:final section, :final collapsed) => SectionTitle(
        title: guide.sections[section].title,
        collapsed: collapsed,
        onToggle: () => _toggleSection(section),
        play: _playOf(
          sectionStart(guide.sections[section], widget.lectures),
          SectionFocus(section),
        ),
        fontScale: scale,
        isCurrent: isCurrent,
        progress: isCurrent ? widget.progress : null,
      ),
      SectionSummaryItem(:final section) => SectionSummary(
        summary: guide.sections[section].summaryText,
        fontScale: scale,
      ),
      PassageHeaderItem(:final section, :final passage) => () {
        final p = guide.sections[section].passages[passage];
        final first = _firstKnown(p.lines);
        return PassageHeader(
          lines: p.lines,
          current: widget.current,
          fontScale: scale,
          incipit: first == null ? null : incipitOf(widget.lineText[first]!),
          onReveal: first == null ? null : () => widget.onReveal(first),
          skip: p.skipReason,
        );
      }(),
      PhrasesItem(:final section, :final passage) => () {
        final p = guide.sections[section].passages[passage];
        final open = _translationOpen(section, passage);
        return PhraseTable(
          phrases: p.phraseList,
          current: widget.current,
          fontScale: scale,
          expanded: open,
          said: _saidOf(section, passage),
          playOf: (i) =>
              _playOf(p.phraseList[i].audio, PhraseFocus(section, passage, i)),
          onToggle: () => setState(() {
            if (!_toggledTranslations.remove((section, passage))) {
              _toggledTranslations.add((section, passage));
            }
          }),
          twoColumns: _twoColumns,
          knownLines: _known,
          onReveal: widget.onReveal,
          wrapRow: (i, row) => _TrackedRow(
            rows: _rows.putIfAbsent((section, passage, i), () => {}),
            child: row,
          ),
        );
      }(),
      BlockItem(:final section, :final passage, :final block) => () {
        final b = guide.blocks[block];
        final p = guide.sections[section].passages[passage];
        final phrases = p.phraseList;
        return BlockView(
          above:
              block == _echoBlock &&
                  widget.showTranslation &&
                  p.hasTranslation &&
                  _translationOpen(section, passage)
              ? NowReadingPhrases(
                  phrases: phrases,
                  current: widget.current,
                  said: _saidOf(section, passage),
                  frozen: _paused || _focus != null,
                  fontScale: scale,
                  twoColumns: _twoColumns,
                  knownLines: _known,
                  onReveal: widget.onReveal,
                )
              : null,
          block: b,
          index: block,
          fontScale: scale,
          isCurrent: isCurrent,
          progress: isCurrent ? widget.progress : null,
          play: _playOf(b.main, BlockFocus(block)),
          classStart: switch (widget.classStarts[block]) {
            final s? => LineClassStart(
              label: s.label,
              onPlay: () =>
                  _playFrom(BlockFocus(block), s.lecture, s.start, asIs: true),
            ),
            null => null,
          },
          collapsed: _foldedDigressions.contains(block),
          onToggle: () => setState(() {
            if (!_foldedDigressions.remove(block))
              _foldedDigressions.add(block);
          }),
        );
      }(),
      LectureDividerItem(:final lectureId, :final ordinal) => LectureDivider(
        ordinal: ordinal,
        title: widget.lectureTitle?.call(lectureId),
      ),
      GuideFooterItem() => InterfaceDirection(
        child: GuideFooter(
          previous: widget.previous,
          next: widget.next,
          onOpen: widget.onOpenChapter,
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentItem;
    final continues = widget.continuesIn;
    final strip = switch (_strip) {
      final s? when s < widget.guide.sections.length => s,
      _ => null,
    };
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, box) {
          _width = box.maxWidth.isFinite ? box.maxWidth : 0;
          final gutter = scrollbarGutter;
          final side = ((_width - gutter - maxContentWidth) / 2).clamp(
            0.0,
            double.infinity,
          );
          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: SelectionArea(
                        key: _listKey,
                        child: ScrollablePositionedList.builder(
                          key: const ValueKey('study-guide-list'),
                          itemScrollController: _scroller,
                          itemPositionsListener: _positions,
                          initialScrollIndex: _initialItem,
                          initialAlignment: _initialAlignment,
                          itemCount: _items.items.length,
                          padding: EdgeInsets.only(
                            left: side,
                            right: side + gutter,
                          ),
                          itemBuilder: _item,
                        ),
                      ),
                    ),
                    if (strip != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Column(
                          key: _stripKey,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SectionStrip(
                              title: widget.guide.sections[strip].title,
                              onContents: _openContents,
                              onFold: () =>
                                  _toggleSection(strip, fromStrip: true),
                            ),
                            // The line the strip cuts through fades out
                            // under it rather than showing half its glyphs.
                            const IgnorePointer(child: SectionStripFade()),
                          ],
                        ),
                      ),
                    // The contents' popover (wide screens), under the strip.
                    Positioned(
                      top: 0,
                      left: 0,
                      child: MenuAnchor(
                        controller: _contentsMenu,
                        alignmentOffset: const Offset(8, 4),
                        style: const MenuStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        onClose: () {
                          final invoker = _contentsInvoker;
                          _contentsInvoker = null;
                          if (invoker != null &&
                              invoker.context != null &&
                              invoker.canRequestFocus) {
                            invoker.requestFocus();
                          }
                        },
                        menuChildren: [
                          SizedBox(
                            width: math.min(440, _width - 16),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: math.max(
                                  120,
                                  math.min(
                                    MediaQuery.sizeOf(context).height * 0.7,
                                    box.maxHeight - 24,
                                  ),
                                ),
                              ),
                              child: _contentsView(popover: true),
                            ),
                          ),
                        ],
                        child: SizedBox(width: 0, height: _anchorTop),
                      ),
                    ),
                    if (_paused && current != null)
                      Positioned(
                        bottom: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: NowPlayingChip(
                            below: _below,
                            onTap: () {
                              setState(() => _paused = false);
                              _resumed();
                              _follow();
                              _onPositions();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (continues != null)
                InterfaceDirection(
                  child: ContinueBar(
                    label: context.l10n.classContinuesIn(continues.label),
                    onOpen: () => widget.onOpenChapter(continues.key),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Adds its context to [rows] while it is mounted.
class _TrackedRow extends StatefulWidget {
  const _TrackedRow({required this.rows, required this.child});

  final Set<BuildContext> rows;
  final Widget child;

  @override
  State<_TrackedRow> createState() => _TrackedRowState();
}

class _TrackedRowState extends State<_TrackedRow> {
  @override
  void initState() {
    super.initState();
    widget.rows.add(context);
  }

  @override
  void didUpdateWidget(_TrackedRow old) {
    super.didUpdateWidget(old);
    if (old.rows != widget.rows) {
      old.rows.remove(context);
      widget.rows.add(context);
    }
  }

  @override
  void dispose() {
    widget.rows.remove(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
