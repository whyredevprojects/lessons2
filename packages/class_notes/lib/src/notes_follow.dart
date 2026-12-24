import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show NowPlayingChip;

import 'notes_timeline.dart';

/// Whether a class page's notes follow the class: one state for all its
/// tabs. On until the listener scrolls by hand.
class NotesFollowing {
  bool on = true;

  /// The start of what the listener tapped, which stays where it is on the
  /// screen: nothing scrolls until the class has reached it and moved on.
  Duration? get held => _held;
  Duration? _held;

  /// Whether the class has reached [held] (it may be loading, or seeking).
  bool reached = false;

  /// The listener tapped a row to play from [start].
  void hold(Duration start) {
    on = true;
    _held = start;
    reached = false;
  }

  void resume() {
    on = true;
    _held = null;
  }

  void pause() {
    on = false;
    _held = null;
  }
}

/// The way back to the row under way, for a tab's [NowPlayingChip]: null
/// while it isn't needed.
typedef NotesWayBack = ({bool below, VoidCallback go});

/// [NowPlayingChip] while there is a [wayBack].
class NotesChip extends StatelessWidget {
  const NotesChip(this.wayBack, {super.key});

  final ValueListenable<NotesWayBack?> wayBack;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: wayBack,
    builder: (context, back, _) => back == null
        ? const SizedBox.shrink()
        : NowPlayingChip(below: back.below, onTap: back.go),
  );
}

/// A tab's rows, as a sliver that follows the class: the row under way is
/// marked and, while [following], scrolled to as it changes.
///
/// It never scrolls while the page's player is in view above the tabs, so
/// it can't take the player from under a finger. A scroll by hand stops the
/// following; it resumes when the row under way is back in view, on a tap
/// on a row, and on the chip. With a screen reader nothing scrolls by
/// itself; the chip is offered instead.
///
/// All rows are laid out at once: any of them can then be scrolled to
/// exactly, and a class has tens of them, not thousands.
class FollowedRows extends StatefulWidget {
  const FollowedRows({
    super.key,
    required this.head,
    required this.timeline,
    required this.position,
    required this.following,
    required this.wayBack,
    required this.builder,
  });

  /// Slivers above the rows: the start of the tab.
  final List<Widget> head;

  /// One entry for each row.
  final NotesTimeline timeline;
  final ValueListenable<Duration?> position;
  final NotesFollowing following;

  /// Set here as the chip is needed.
  final ValueNotifier<NotesWayBack?> wayBack;

  final Widget Function(BuildContext context, int row, {required bool current})
  builder;

  @override
  State<FollowedRows> createState() => _FollowedRowsState();
}

class _FollowedRowsState extends State<FollowedRows> {
  /// Where a followed row's top goes, as a share of the view.
  static const _landing = 0.15;

  /// A row taller than the view is in view while it spans this share.
  static const _tallAt = 0.4;

  /// Farther than this many views it jumps.
  static const _animateWithin = 3;

  /// The page's space between the tab bar and the notes, at most.
  static const _slack = 24.0;

  final _startKey = GlobalKey();
  final _rowKeys = <GlobalKey>[];

  ScrollPosition? _scroll;
  int? _current;

  /// While a scroll of ours runs.
  bool _moving = false;
  int _moves = 0;
  bool _checking = false;
  bool _scrolledByHand = false;
  double? _viewExtent;

  bool get _screenReader => MediaQuery.accessibleNavigationOf(context);

  NotesFollowing get _following => widget.following;

  @override
  void initState() {
    super.initState();
    _fitKeys();
    _current = widget.timeline.at(widget.position.value);
    widget.position.addListener(_onPosition);
    // Opened at the row under way. Not animated: there is nothing to come
    // from.
    _afterLayout(() {
      widget.wayBack.value = null;
      if (_following.on) {
        _following.resume();
        if (!_screenReader) _show(animate: false);
      }
      _check();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.of(context).position;
    if (scroll == _scroll) return;
    _unlisten();
    _scroll = scroll
      ..addListener(_onScroll)
      ..isScrollingNotifier.addListener(_onScrollEnd);
  }

  @override
  void didUpdateWidget(FollowedRows old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position) {
      old.position.removeListener(_onPosition);
      widget.position.addListener(_onPosition);
    }
    // Another language: the same moment is marked, nothing scrolls.
    _fitKeys();
    _current = widget.timeline.at(widget.position.value);
    _afterLayout(_check);
  }

  @override
  void dispose() {
    widget.position.removeListener(_onPosition);
    _unlisten();
    super.dispose();
  }

  void _unlisten() {
    _scroll?.removeListener(_onScroll);
    _scroll?.isScrollingNotifier.removeListener(_onScrollEnd);
  }

  void _fitKeys() {
    final count = widget.timeline.rows.length;
    while (_rowKeys.length < count) {
      _rowKeys.add(GlobalKey());
    }
    _rowKeys.length = count;
  }

  void _afterLayout(VoidCallback f) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) f();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _onPosition() {
    final current = widget.timeline.at(widget.position.value);
    if (current != null &&
        widget.timeline.rows[current].start == _following.held) {
      _following.reached = true;
    }
    if (current == _current) return;
    setState(() => _current = current);
    _afterLayout(() {
      _follow();
      _check();
    });
  }

  /// The row under way changed.
  void _follow() {
    final current = _current;
    if (!_following.on || current == null) return;
    final held = _following.held;
    if (held != null) {
      if (!_following.reached || widget.timeline.rows[current].start == held) {
        return;
      }
      _following.resume();
    }
    if (!_screenReader) _show();
  }

  void _onScroll() {
    if (_moving) return;
    _scrolledByHand = true;
    _scheduleCheck();
  }

  void _onScrollEnd() {
    if (!_moving) _scheduleCheck();
  }

  // After the frame: a page that scrolls to open another tab is not a
  // scroll by hand, and by then this tab is gone.
  void _scheduleCheck() {
    if (_checking) return;
    _checking = true;
    _afterLayout(() {
      _checking = false;
      if (_scrolledByHand) {
        _scrolledByHand = false;
        // With the player in view nothing scrolls anyway: whoever comes back
        // down starts over.
        (_view()?.playerGone ?? false)
            ? _following.pause()
            : _following.resume();
      }
      _check();
    });
  }

  /// Resumes following once the row under way is back in view and the
  /// scroll is over; offers the way back while it is out of view.
  void _check() {
    final view = _view();
    final row = view == null ? null : _rowIn(view);
    if (view == null || row == null || !view.playerGone) {
      widget.wayBack.value = null;
      return;
    }
    if (_isShown(row, view)) {
      if (!_following.on && !_scroll!.isScrollingNotifier.value) {
        _following.resume();
      }
      widget.wayBack.value = null;
      return;
    }
    if (_moving || (_following.on && !_screenReader)) {
      widget.wayBack.value = null;
      return;
    }
    final below = row.top > 0;
    if (widget.wayBack.value?.below != below) {
      widget.wayBack.value = (below: below, go: _goBack);
    }
  }

  void _goBack() {
    _following.resume();
    _show();
    _check();
  }

  /// Scrolls to the row under way, unless it is in view or the player is.
  Future<void> _show({bool animate = true}) async {
    final scroll = _scroll!;
    final view = _view();
    final row = view == null ? null : _rowIn(view);
    if (view == null || row == null || !view.playerGone) return;
    if (_isShown(row, view)) return;
    final double to = (scroll.pixels + row.top - view.height * _landing).clamp(
      view.first,
      math.max(view.first, scroll.maxScrollExtent),
    );
    final move = ++_moves;
    _moving = true;
    if (!animate ||
        MediaQuery.disableAnimationsOf(context) ||
        (to - scroll.pixels).abs() > _animateWithin * view.height) {
      scroll.jumpTo(to);
    } else {
      await scroll.animateTo(
        to,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
    if (move != _moves) return;
    _moving = false;
    if (mounted) _scheduleCheck();
  }

  /// The part of the scroll view the notes show in.
  _View? _view() {
    final scroll = _scroll;
    final start = _startKey.currentContext?.findRenderObject();
    if (scroll == null ||
        !scroll.hasContentDimensions ||
        start == null ||
        !start.attached) {
      return null;
    }
    final viewport = RenderAbstractViewport.of(start);
    // The offset that puts the notes' start at the top, under what is
    // pinned there (the tab bar).
    final reveal = viewport.getOffsetToReveal(start, 0).offset;
    final before =
        (start.parent! as RenderSliver).constraints.precedingScrollExtent;
    // Nothing pinned: the notes have a scroll view to themselves, beside
    // the player.
    final pinned = math.max(0.0, before - reveal);
    final first = pinned == 0
        ? scroll.minScrollExtent
        : math.max(scroll.minScrollExtent, reveal - _slack);
    return _View(
      viewport: viewport,
      height: scroll.viewportDimension - pinned,
      first: first,
      playerGone: scroll.pixels >= first - precisionErrorTolerance,
    );
  }

  /// The row under way, from the top of [view].
  ({double top, double height})? _rowIn(_View view) {
    final current = _current;
    if (current == null) return null;
    final box = _rowKeys[current].currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return (
      top: view.viewport.getOffsetToReveal(box, 0).offset - _scroll!.pixels,
      height: box.size.height,
    );
  }

  bool _isShown(({double top, double height}) row, _View view) {
    final bottom = row.top + row.height;
    if (row.height <= view.height) {
      // A pixel's grace, for rounding.
      return row.top >= -1 && bottom <= view.height + 1;
    }
    final at = view.height * _tallAt;
    return row.top <= at && bottom >= at;
  }

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(
    slivers: [
      SliverLayoutBuilder(
        builder: (context, constraints) {
          // The mini player coming or going resizes the view: the chip may
          // be needed, or not, without a scroll.
          if (constraints.viewportMainAxisExtent != _viewExtent) {
            _viewExtent = constraints.viewportMainAxisExtent;
            _afterLayout(_check);
          }
          return SliverToBoxAdapter(child: SizedBox(key: _startKey));
        },
      ),
      ...widget.head,
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < _rowKeys.length; i++)
              KeyedSubtree(
                key: _rowKeys[i],
                child: widget.builder(context, i, current: i == _current),
              ),
          ],
        ),
      ),
      // Room for the chip under the last row.
      const SliverToBoxAdapter(child: SizedBox(height: 48)),
    ],
  );
}

class _View {
  const _View({
    required this.viewport,
    required this.height,
    required this.first,
    required this.playerGone,
  });

  final RenderAbstractViewport viewport;

  /// Its height, without what is pinned over it.
  final double height;

  /// The least offset with the player out of view.
  final double first;
  final bool playerGone;
}
