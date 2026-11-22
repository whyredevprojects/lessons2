import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../logic/guide_items.dart';
import '../model/study_chapter.dart';
import 'block_view.dart';
import 'guide_parts.dart';
import 'phrase_table.dart';

/// A class's short name for "Play class 059 from 2:14": the leading number
/// of its id, else its id.
String classShortName(String lectureId) =>
    RegExp(r'^\d+').firstMatch(lectureId)?.group(0) ?? lectureId;

/// The study guide of a chapter as a lazy list (the guide flattened,
/// [GuideItems]), synced to the class: the block the class is on
/// ([currentBlock]) is marked and kept in view, the phrases of the lines
/// being read ([current]) highlighted. Pure: data in, actions out.
///
/// Following: when the block changes, the list scrolls it to 15% down the
/// pane (unless it is wholly in view already). A scroll by hand pauses
/// that (the "Now playing" chip then brings it back); following resumes on
/// the chip, on any play ([plays]) and when the reader scrolls the block
/// back into view. Folded sections and digressions stay folded: the
/// section's title carries the rail instead.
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
    required this.progress,
    required this.onPlay,
    required this.onReveal,
    required this.onOpenChapter,
    this.teacher,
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
  });

  final StudyChapter guide;

  /// The lines being read (the reader's follow along).
  final ValueListenable<Set<String>> current;

  /// Notifies on each play the reader asks for: following resumes.
  final Listenable plays;

  /// How far the class is through [currentBlock] (its rail).
  final ValueListenable<double?> progress;

  /// A block's play button: class [lecture] from [start] seconds.
  final void Function(String lecture, double start) onPlay;

  /// Shows a line in the text (a phrase or a passage's incipit tapped).
  final ValueChanged<String> onReveal;
  final ValueChanged<String> onOpenChapter;

  final String? teacher;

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

  @override
  State<StudyGuidePane> createState() => StudyGuidePaneState();
}

class StudyGuidePaneState extends State<StudyGuidePane> {
  static const _followAlignment = 0.15;
  static const _followDuration = Duration(milliseconds: 350);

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

  /// Where the list starts (set before its first build).
  int _initialItem = 0;
  double _initialAlignment = 0;

  bool _paused = false;

  /// Whether the current block is below the view (the chip's arrow).
  bool _below = true;

  /// The section whose title is pinned at the top, or null.
  int? _strip;

  /// The pane's width, for the phrases' columns.
  double _width = 0;

  Set<String>? _knownLines;

  /// Whether following is paused by a scroll by hand (for tests).
  bool get isFollowPaused => _paused;

  /// Where item [item]'s top is, as a share of the view, or null when it
  /// isn't laid out (for tests).
  double? topOf(int item) => _positionOf(item)?.itemLeadingEdge;

  /// The items, as the list shows them (for tests).
  GuideItems get items => _items;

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
    _setInitialPlace();
    widget.plays.addListener(_resume);
    _positions.itemPositions.addListener(_onPositions);
  }

  @override
  void didUpdateWidget(StudyGuidePane old) {
    super.didUpdateWidget(old);
    if (old.plays != widget.plays) {
      old.plays.removeListener(_resume);
      widget.plays.addListener(_resume);
    }
    if (old.lineText != widget.lineText) _knownLines = null;
    if (old.guide != widget.guide) {
      _collapsedSections.clear();
      _foldedDigressions.clear();
      _toggledTranslations.clear();
      _paused = false;
      _rebuildItems();
      _afterLayout(() => _jumpTo(_currentItem ?? 0, _followAlignment));
      return;
    }
    if (!listEquals(old.lectures, widget.lectures)) _rebuildItems();
    if (old.fontScale != widget.fontScale) _reanchor();
    if (old.currentBlock != widget.currentBlock) {
      _afterLayout(_paused ? _onPositions : _follow);
    }
  }

  @override
  void dispose() {
    widget.plays.removeListener(_resume);
    _positions.itemPositions.removeListener(_onPositions);
    super.dispose();
  }

  void _afterLayout(VoidCallback f) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) f();
      });

  void _rebuildItems() {
    _items = GuideItems(
      widget.guide,
      lectures: widget.lectures,
      collapsed: _collapsedSections,
    );
    _sectionOf = [];
    _sectionTitle = {};
    int? section;
    for (final (i, item) in _items.items.indexed) {
      switch (item) {
        case SectionTitleItem(section: final s):
          section = s;
          _sectionTitle[s] = i;
        case GuideFooterItem():
          section = null;
        default:
      }
      _sectionOf.add(section);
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

  bool get _ready => mounted && _scroller.isAttached;

  ItemPosition? _positionOf(int i) {
    for (final p in _positions.itemPositions.value) {
      if (p.index == i) return p;
    }
    return null;
  }

  /// Whether item [i] is wholly in view (one taller than the view: its top
  /// is in view).
  bool _isVisible(int i) {
    final p = _positionOf(i);
    if (p == null) return false;
    const slack = 0.002;
    if (p.itemTrailingEdge - p.itemLeadingEdge > 1) {
      return p.itemLeadingEdge >= -slack && p.itemLeadingEdge < 1;
    }
    return p.itemLeadingEdge >= -slack && p.itemTrailingEdge <= 1 + slack;
  }

  void _jumpTo(int i, double alignment) {
    if (!_ready) return;
    _scroller.jumpTo(index: i, alignment: alignment);
  }

  /// Scrolls item [i]'s top to 15% down the pane (a jump under reduced
  /// motion).
  void _show(int i) {
    if (!_ready) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _jumpTo(i, _followAlignment);
    } else {
      _scroller.scrollTo(
        index: i,
        alignment: _followAlignment,
        duration: _followDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  /// Brings the current block into view, unless following is paused or it
  /// is already in view.
  void _follow() {
    final i = _currentItem;
    if (_paused || i == null || !_ready || _isVisible(i)) return;
    _show(i);
  }

  /// Following resumes, and catches up.
  void _resume() {
    if (!mounted) return;
    if (_paused) setState(() => _paused = false);
    _afterLayout(_follow);
  }

  /// Keeps the first item in view where it was when the guide reflows (the
  /// text size changed).
  void _reanchor() {
    final first = _firstVisible();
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
    if (n is UserScrollNotification &&
        n.direction != ScrollDirection.idle &&
        _currentItem != null &&
        !_paused) {
      setState(() => _paused = true);
    }
    if (n is ScrollEndNotification && _paused) {
      // Scrolled back to the block: following again (once the positions
      // are those of where the scroll stopped).
      _afterLayout(() {
        final current = _currentItem;
        if (_paused && current != null && _isVisible(current)) {
          setState(() => _paused = false);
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
  }

  void _toggleSection(int section, {bool fromStrip = false}) {
    setState(() {
      if (!_collapsedSections.remove(section)) _collapsedSections.add(section);
      _rebuildItems();
    });
    final title = _sectionTitle[section];
    if (fromStrip && title != null) _afterLayout(() => _jumpTo(title, 0));
  }

  void _play(StudyBlock block) {
    final main = block.main;
    final start = main?.start;
    if (main == null || start == null) return;
    _resume();
    widget.onPlay(main.lecture, start);
  }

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
        fontScale: scale,
        overviewOpen: _overviewOpen,
        onOverview: () => setState(() => _overviewOpen = !_overviewOpen),
      ),
      SectionTitleItem(:final section, :final collapsed) => SectionTitle(
        title: guide.sections[section].title,
        collapsed: collapsed,
        onToggle: () => _toggleSection(section),
        fontScale: scale,
        isCurrent: isCurrent,
        progress: isCurrent ? widget.progress : null,
      ),
      SectionSummaryItem(:final section) => SectionSummary(
        summary: guide.sections[section].summary!,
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
          skip: p.skip,
        );
      }(),
      PhrasesItem(:final section, :final passage) => () {
        final p = guide.sections[section].passages[passage];
        final open =
            (p.skip != PassageSkip.noRecording) !=
            _toggledTranslations.contains((section, passage));
        return PhraseTable(
          phrases: p.phrases,
          current: widget.current,
          fontScale: scale,
          expanded: open,
          onToggle: () => setState(() {
            if (!_toggledTranslations.remove((section, passage))) {
              _toggledTranslations.add((section, passage));
            }
          }),
          twoColumns: _width.clamp(0, 680) >= PhraseTable.twoColumnsFrom,
          knownLines: _known,
          onReveal: widget.onReveal,
        );
      }(),
      BlockItem(:final block) => () {
        final b = guide.blocks[block];
        final main = b.main;
        final start = main?.start;
        return BlockView(
          block: b,
          index: block,
          fontScale: scale,
          isCurrent: isCurrent,
          progress: isCurrent ? widget.progress : null,
          play: main == null || start == null
              ? null
              : BlockPlay(
                  start: start,
                  onPressed: () => _play(b),
                  otherClass:
                      widget.playing != null && main.lecture != widget.playing
                      ? classShortName(main.lecture)
                      : null,
                ),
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
      GuideFooterItem() => GuideFooter(
        previous: widget.previous,
        next: widget.next,
        onOpen: widget.onOpenChapter,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentItem;
    final continues = widget.continuesIn;
    final strip = _strip;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, box) {
          _width = box.maxWidth.isFinite ? box.maxWidth : 0;
          final side = ((_width - 680) / 2).clamp(0.0, double.infinity);
          return Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: _onScroll,
                      child: SelectionArea(
                        child: ScrollablePositionedList.builder(
                          key: const ValueKey('study-guide-list'),
                          itemScrollController: _scroller,
                          itemPositionsListener: _positions,
                          initialScrollIndex: _initialItem,
                          initialAlignment: _initialAlignment,
                          itemCount: _items.items.length,
                          padding: EdgeInsets.only(right: side),
                          itemBuilder: _item,
                        ),
                      ),
                    ),
                    if (strip != null)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: SectionStrip(
                          title: widget.guide.sections[strip].title,
                          onTap: () => _toggleSection(strip, fromStrip: true),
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
                              _follow();
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (continues != null)
                ContinueBar(
                  label: 'The class continues in ${continues.label}',
                  onOpen: () => widget.onOpenChapter(continues.key),
                ),
            ],
          );
        },
      ),
    );
  }
}
