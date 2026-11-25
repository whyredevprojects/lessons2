import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:text_shell/text_shell_plugin.dart';

import '../logic/guide_items.dart';
import '../widgets/study_guide_pane.dart';

/// One of the two panes kept together.
enum TogetherPane { text, guide }

/// Keeps the reader's text and the study guide scrolled together (the
/// "Keep text and guide together" preference): once the reader's own
/// scroll of one pane (the leader) comes to rest, the other (the follower)
/// is brought to the same passage. Not a continuous tracking: the follower
/// moves once the leader has been idle for [idle].
///
/// Matching is by passage, at fixed anchors: the text's line a quarter
/// down its pane ([ReaderView.anchorLine]; a line no passage has counts
/// as the passage before it), the guide's item 15% down
/// ([StudyGuidePaneState.anchorItem]). Nothing moves when the anchor's
/// passage is the one last matched, nor when the follower shows it already.
///
/// Only the reader's own scrolls lead: a pane leads from the last pointer
/// down, wheel or key scroll in it ([TogetherWatch]), through its fling;
/// on the text, only scrolls the reader reports as the reader's
/// ([ReaderScrollCause.user]). Follow along, reveals, reflows, the
/// follower's own move and the like never do.
///
/// While a class plays, each pane follows it by itself; a pane led away
/// from it holds: the guide led by the text pauses its following until the
/// text's own following catches up, and the text led by the guide holds
/// ([ReaderScope.pauseFollow]) until the guide resumes.
class ScrollTogether {
  ScrollTogether({required this.scope, required this.pane}) {
    scope.view.addListener(_onView);
    scope.followPaused.addListener(_onFollowPaused);
  }

  /// How long the leader rests before the follower moves.
  static const idle = Duration(milliseconds: 250);

  /// Where the text's passage goes, and the share of the text's pane at
  /// each end outside its middle (a passage already there doesn't move).
  static const textAlignment = 0.25;
  static const textMargin = 0.15;

  final ReaderScope scope;
  final GlobalKey<StudyGuidePaneState> pane;

  /// Whether moves jump rather than animate (reduced motion).
  bool jump = false;

  bool _enabled = false;
  final _text = _Input();
  final _guide = _Input();
  TogetherPane? _leader;
  Timer? _idle;

  /// The passage last matched, by its first line ('' for the text's top).
  String? _matched;

  /// The guide's following paused because the text led it away.
  bool _guideHeld = false;

  /// Letting go of the text's hold because the text leads now (the guide
  /// doesn't resume for that).
  bool _textLeads = false;

  /// Whether the panes are linked now: the preference on, in a split
  /// showing both. Turned off, the text's hold is let go.
  bool get enabled => _enabled;
  set enabled(bool on) {
    if (on == _enabled) return;
    _enabled = on;
    if (on) return;
    _idle?.cancel();
    _leader = null;
    _matched = null;
    _guideHeld = false;
    // Not mid-build: letting go moves the text and resumes the guide.
    scheduleMicrotask(() {
      if (!_enabled && !_disposed && scope.followPaused.value) {
        scope.resumeFollow();
      }
    });
  }

  bool _disposed = false;

  void dispose() {
    _disposed = true;
    _idle?.cancel();
    scope.view.removeListener(_onView);
    scope.followPaused.removeListener(_onFollowPaused);
  }

  _Input _of(TogetherPane p) => p == TogetherPane.text ? _text : _guide;

  void _lead(TogetherPane p) {
    if (_leader == p) return;
    _idle?.cancel();
    _leader = p;
  }

  // ── What the reader does (TogetherWatch) ──

  void pointerDown(TogetherPane p) {
    final input = _of(p);
    input.pointers++;
    input.nudged = false;
    _lead(p);
  }

  void pointerUp(TogetherPane p) {
    final input = _of(p);
    if (input.pointers > 0) input.pointers--;
  }

  void signal(TogetherPane p, PointerSignalEvent e) {
    if (e is! PointerScrollEvent) return;
    _of(p).nudged = true;
    _lead(p);
    if (_enabled) _restart();
  }

  void key(TogetherPane p, KeyEvent e) {
    if (e is KeyUpEvent || !_scrollKeys.contains(e.logicalKey)) return;
    _of(p).nudged = true;
    _lead(p);
  }

  void scroll(TogetherPane p, ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return;
    final input = _of(p);
    switch (n) {
      case ScrollStartNotification(:final dragDetails):
        if (input.pointers > 0 && dragDetails != null) input.dragging = true;
      case ScrollUpdateNotification():
        if (_enabled &&
            _leader == p &&
            input.user &&
            (p == TogetherPane.guide ||
                scope.view.value.cause == ReaderScrollCause.user)) {
          _restart();
        }
      case ScrollEndNotification():
        input.dragging = false;
        input.nudged = false;
      default:
    }
  }

  void _restart() {
    _idle?.cancel();
    _idle = Timer(idle, _settled);
  }

  // ── The leader at rest ──

  void _settled() {
    _idle = null;
    if (!_enabled || _disposed) return;
    switch (_leader) {
      case TogetherPane.text:
        _fromText();
      case TogetherPane.guide:
        final i = pane.currentState?.anchorItem;
        if (i != null) _alignText(i, explicit: false);
      case null:
    }
  }

  /// The text led: the guide shows the passage at the text's anchor.
  Future<void> _fromText() async {
    final guide = pane.currentState;
    final view = scope.view.value;
    final line = view.anchorLine ?? view.visible.keys.lastOrNull;
    if (guide == null || line == null) return;
    final items = guide.items;
    final item = items.itemOfTextLine(line, view.order);
    final passage = item == null ? null : items.firstLineOf(item);
    if (item == null || passage == null || passage == _matched) return;
    _matched = passage;
    _guideHeld = false;
    // The text leads now: a hold the guide put on it is over (its quiet
    // window from the reader's scroll still applies).
    if (scope.followPaused.value) {
      _textLeads = true;
      scope.resumeFollow();
      _textLeads = false;
    }
    final moved = await guide.showTogether(item);
    if (moved && _leader == TogetherPane.text && guide.mounted) {
      _guideHeld = guide.isFollowPaused;
    }
  }

  /// A contents row was shown in the guide ([item]): the text goes to its
  /// passage too, an explicit link.
  void contentsJump(int item) {
    if (!_enabled) return;
    _idle?.cancel();
    _leader = TogetherPane.guide;
    _alignText(item, explicit: true);
  }

  /// The guide led to [item]: the text shows its passage's first line a
  /// quarter down (the guide's header: the text's top), unless the passage
  /// is the one last matched or (not [explicit]) already in the middle of
  /// the text. With the guide's following paused, the text's holds.
  void _alignText(int item, {required bool explicit}) {
    final guide = pane.currentState;
    if (guide == null) return;
    final items = guide.items;
    if (item < 0 || item >= items.items.length) return;
    final view = scope.view.value;
    final top = items.items[item] is GuideHeaderItem;
    final lines = top
        ? view.order.take(1).toList()
        : [
            for (final l in items.linesOf(item))
              if (view.order.contains(l)) l,
          ];
    final passage = top ? '' : items.firstLineOf(item);
    if (lines.isEmpty || passage == null) return;
    if (!explicit && passage == _matched) return;
    _matched = passage;
    _guideHeld = false;
    final shown = top
        ? (view.visible[lines.first]?.top ?? -1) >= 0
        : lines.any((l) {
            final e = view.visible[l];
            return e != null &&
                e.top >= textMargin - 0.001 &&
                e.bottom <= 1 - textMargin + 0.001;
          });
    if (explicit || !shown) {
      scope.alignLine(
        lines.first,
        // The top: the first line at the foot of the pane, which the
        // scroll stops short of, at the very top.
        alignment: top ? 1 : textAlignment,
        animate: !jump,
      );
    }
    if (guide.isFollowPaused) scope.pauseFollow();
  }

  // ── The panes' own following ──

  /// The text's follow along caught up: a guide held for it resumes.
  void _onView() {
    if (!_guideHeld || scope.view.value.cause != ReaderScrollCause.follow) {
      return;
    }
    _guideHeld = false;
    scheduleMicrotask(() => pane.currentState?.resumeFollowing());
  }

  /// The text let go of its hold (a play, the followed line scrolled back
  /// into view, the guide resuming): so does the guide.
  void _onFollowPaused() {
    if (scope.followPaused.value || _textLeads) return;
    scheduleMicrotask(() => pane.currentState?.resumeFollowing());
  }
}

/// What the reader is doing in one pane.
class _Input {
  int pointers = 0;

  /// A drag scroll started by a pointer here, until the scroll (and its
  /// fling) ends.
  bool dragging = false;

  /// A wheel or key scroll, until the scroll ends.
  bool nudged = false;

  bool get user => dragging || nudged;
}

final _scrollKeys = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.pageDown,
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
  LogicalKeyboardKey.space,
};

/// Tells [together] what the reader does in [pane] ([child]): pointers
/// down and up, wheel and key scrolls, and its scrolls.
class TogetherWatch extends StatelessWidget {
  const TogetherWatch({
    super.key,
    required this.together,
    required this.pane,
    required this.child,
  });

  final ScrollTogether together;
  final TogetherPane pane;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => together.pointerDown(pane),
    onPointerUp: (_) => together.pointerUp(pane),
    onPointerCancel: (_) => together.pointerUp(pane),
    onPointerPanZoomStart: (_) => together.pointerDown(pane),
    onPointerPanZoomEnd: (_) => together.pointerUp(pane),
    onPointerSignal: (e) => together.signal(pane, e),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, e) {
        together.key(pane, e);
        return KeyEventResult.ignored;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          together.scroll(pane, n);
          return false;
        },
        child: child,
      ),
    ),
  );
}
