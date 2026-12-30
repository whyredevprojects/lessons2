import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';

import '../plugin/text_extension.dart';
import '../data/line_words.dart';
import 'reader_model.dart';
import 'words_highlight.dart';

/// Scrolls and measures the reader's text: which lines are in view, the
/// topmost one, bringing a line into view, and keeping the reader's place
/// when the text reflows. Each move it makes is tagged with its cause where
/// it starts; a move it didn't start is the reader's own. What is in view,
/// and why it last moved, is published as [view].
///
/// Every line is laid out (the reader is a Column in a scroll view), so a
/// line's [keyFor] context is always there to measure and scroll to. Owns
/// the [controller]; [dispose] it with the page.
class LineScroller {
  LineScroller({ScrollQuiet? quiet}) : quiet = quiet ?? ScrollQuiet();

  /// Where the reader's eye goes on a line opened at.
  static const anchorAlignment = 0.25;

  final controller = ScrollController();

  /// Put on the scroll view, the frame lines are measured against.
  final viewportKey = GlobalKey();

  /// When the reader last scrolled by hand (follow-along waits after it).
  final ScrollQuiet quiet;

  /// Whether the reader has not scrolled by hand within the [quiet] window
  /// (by `package:clock`, so tests can move time on).
  bool get isQuiet => quiet.isQuiet(clock.now());

  /// How long until the reader's last scroll by hand is outside the [quiet]
  /// window (zero when it already is).
  Duration get quietLeft => quiet.left(clock.now());

  final _lineKeys = <String, GlobalKey>{};

  /// Line ids in document order (for [topmostLine]); set on each layout.
  List<String> order = const [];

  /// What the text shows and why it last moved, published as it scrolls
  /// and settles. Measured only while something listens (and once more when
  /// the first listener comes): the reader without a pane kept in step with
  /// it measures nothing as it scrolls.
  late final view = _ViewNotifier(() => publish(_last, force: true));

  /// Why the text last moved (kept whether or not [view] is listened to).
  ReaderScrollCause get lastCause => _last;
  ReaderScrollCause _last = ReaderScrollCause.open;

  /// The line opened at, kept in place across reflows (fonts arriving)
  /// until the reader scrolls.
  String? _anchor;

  /// The cause of the move under way that this started, until it ends or
  /// the reader takes over; null for the reader's own.
  ReaderScrollCause? _cause;

  /// Tells a move's end from a later move's (they can overlap).
  int _moves = 0;
  bool _disposed = false;

  GlobalKey keyFor(String lineId) =>
      _lineKeys.putIfAbsent(lineId, () => GlobalKey(debugLabel: lineId));

  /// Whether [lineId] has been laid out (so it can be scrolled to).
  bool isLaidOut(String lineId) => _lineKeys[lineId]?.currentContext != null;

  RenderBox? get _viewport =>
      viewportKey.currentContext?.findRenderObject() as RenderBox?;

  /// The line's vertical extent relative to the viewport, or null when it
  /// is not laid out.
  ({double top, double bottom})? _extent(String lineId) {
    final vp = _viewport;
    final box = _lineKeys[lineId]?.currentContext?.findRenderObject();
    if (vp == null || box is! RenderBox || !box.attached || !vp.attached) {
      return null;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: vp).dy;
    return (top: top, bottom: top + box.size.height);
  }

  /// [_extent] of [words], or null when they are not laid out.
  ({double top, double bottom})? _extentOf(LineWords words) {
    RenderWordsHighlight? line;
    void find(RenderObject o) {
      if (line != null) return;
      if (o is RenderWordsHighlight) {
        line = o;
      } else {
        o.visitChildren(find);
      }
    }

    final e = _extent(words.lineId);
    final box = _lineKeys[words.lineId]?.currentContext?.findRenderObject();
    if (e == null || box is! RenderBox) return null;
    find(box);
    final rect = line?.rectOf(words);
    if (rect == null) return null;
    final by = line!.localToGlobal(Offset.zero, ancestor: box).dy;
    return (top: e.top + by + rect.top, bottom: e.top + by + rect.bottom);
  }

  /// Whether [lineId] is taller than the view.
  bool isTall(String lineId) {
    final e = _extent(lineId);
    final height = _viewport?.size.height;
    return e != null && height != null && e.bottom - e.top > height;
  }

  /// Whether [words] are wholly in view, or fill it from their top; null when
  /// unknown.
  bool? areVisible(LineWords words) => _shows(_extentOf(words));

  /// Whether anything from [words] through [next], the ones read after them,
  /// is in view; with no [next], anything after them, and with one before
  /// them, only they. Null when unknown.
  bool? betweenInView(LineWords words, LineWords? next) {
    final from = _extentOf(words);
    final height = _viewport?.size.height;
    if (from == null || height == null) return null;
    final to = next == null ? null : _extentOf(next);
    if (next != null && to == null) return null;
    final bottom = to == null || to.bottom > from.bottom
        ? to?.bottom ?? double.infinity
        : from.bottom;
    return bottom > 8 && from.top < height - 8;
  }

  /// Whether [lineId] is wholly in view (null when unknown). A line taller
  /// than the view is in view when it fills it from its top.
  bool? isVisible(String lineId) => _shows(_extent(lineId));

  bool? _shows(({double top, double bottom})? e) {
    final vp = _viewport;
    if (e == null || vp == null) return null;
    final height = vp.size.height;
    // Sub-pixel slack: a line scrolled flush to an edge is in view.
    const slack = 1.0;
    if (e.bottom - e.top > height) {
      return e.top >= -slack && e.top < height;
    }
    return e.top >= -slack && e.bottom <= height + slack;
  }

  /// Whether any of [lineIds] shows in the view, by more than a sliver.
  bool anyInView(Iterable<String> lineIds) {
    final height = _viewport?.size.height;
    if (height == null) return false;
    return lineIds.any((id) {
      final e = _extent(id);
      return e != null && e.bottom > 8 && e.top < height - 8;
    });
  }

  /// The first line whose bottom is below the viewport's top.
  String? topmostLine() {
    for (var i = _firstBelow(8); i < order.length; i++) {
      final e = _extent(order[i]);
      if (e != null && e.bottom > 8) return order[i];
    }
    return null;
  }

  /// The index in [order] of the first line whose bottom is below [y] (in
  /// the viewport): a binary search, the lines being laid out in reading
  /// order down the page; a line not laid out stops it at the start.
  int _firstBelow(double y) {
    var lo = 0;
    var hi = order.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      final e = _extent(order[mid]);
      if (e == null) return 0;
      if (e.bottom > y) {
        hi = mid;
      } else {
        lo = mid + 1;
      }
    }
    return lo;
  }

  Future<void> _scrollTo(
    String lineId, {
    required double alignment,
    required ReaderScrollCause cause,
    Duration duration = Duration.zero,
  }) async {
    final context = _lineKeys[lineId]?.currentContext;
    if (context == null) return;
    final move = ++_moves;
    _cause = cause;
    try {
      await Scrollable.ensureVisible(
        context,
        alignment: alignment,
        duration: duration,
        curve: Curves.easeInOut,
      );
    } finally {
      if (move == _moves) _cause = null;
    }
  }

  /// Brings [lineId] to the middle of the view (one taller than the view,
  /// its start to the top), animated, unless it is already wholly in view:
  /// following a class ([cause] follow), or going to one just chosen.
  /// Whether it moved.
  bool bringIntoView(
    String lineId, {
    ReaderScrollCause cause = ReaderScrollCause.reveal,
  }) {
    if (isVisible(lineId) == true) return false;
    _anchor = null;
    _scrollTo(
      lineId,
      alignment: isTall(lineId) ? 0 : 0.5,
      cause: cause,
      duration: const Duration(milliseconds: 450),
    );
    return true;
  }

  /// Scrolls [lineId]'s top to [alignment] of the view (as far as the
  /// text scrolls), wherever it is: a plugin aligning the text to its own
  /// pane. Over 300 ms when [animate], else at once.
  void alignLine(
    String lineId, {
    required double alignment,
    bool animate = true,
  }) {
    final e = _extent(lineId);
    if (e == null) return;
    _align(
      e.top,
      alignment: alignment,
      cause: ReaderScrollCause.plugin,
      duration: animate ? const Duration(milliseconds: 300) : null,
    );
  }

  /// Follow along going to [words], in a line too tall to show whole: they
  /// go where the eye does on a line opened at.
  void bringWords(LineWords words) {
    final e = _extentOf(words);
    if (e == null) return;
    _align(
      e.top,
      alignment: anchorAlignment,
      cause: ReaderScrollCause.follow,
      duration: const Duration(milliseconds: 450),
    );
  }

  /// Scrolls what is at [top] in the view to [alignment] of it, at once
  /// without a [duration].
  void _align(
    double top, {
    required double alignment,
    required ReaderScrollCause cause,
    required Duration? duration,
  }) {
    final vp = _viewport;
    if (vp == null || !controller.hasClients) return;
    _anchor = null;
    final p = controller.position;
    final target = (p.pixels + top - alignment * vp.size.height).clamp(
      p.minScrollExtent,
      p.maxScrollExtent,
    );
    final move = ++_moves;
    _cause = cause;
    void done() {
      if (move == _moves) _cause = null;
    }

    if (duration != null) {
      p
          .animateTo(target, duration: duration, curve: Curves.easeInOut)
          .whenComplete(done);
    } else {
      p.jumpTo(target);
      done();
    }
  }

  /// Opens the text at [lineId] (a quarter down) and keeps it there across
  /// reflows until the reader scrolls.
  void openAt(String lineId) {
    _anchor = lineId;
    _scrollTo(
      lineId,
      alignment: anchorAlignment,
      cause: ReaderScrollCause.open,
    );
  }

  /// Publishes what is in view now, moved for [cause] ([view]), when
  /// anything listens to it (or [force]).
  void publish(
    ReaderScrollCause cause, {
    bool settled = true,
    bool force = false,
  }) {
    _last = cause;
    if (_disposed || !(force || view.listened)) return;
    final vp = _viewport;
    if (vp == null || !vp.attached || !vp.hasSize || vp.size.height <= 0) {
      return;
    }
    final height = vp.size.height;
    final visible = <String, LineExtent>{};
    String? top;
    String? anchor;
    // Only the lines in view are measured.
    for (var i = _firstBelow(0); i < order.length; i++) {
      final id = order[i];
      final e = _extent(id);
      if (e == null) continue;
      if (top == null && e.bottom > 8) top = id;
      if (anchor == null && e.top >= anchorAlignment * height - 0.5) {
        anchor = id;
      }
      if (e.bottom > 0 && e.top < height) {
        visible[id] = (top: e.top / height, bottom: e.bottom / height);
      } else if (e.top >= height) {
        break;
      }
    }
    view.value = ReaderView(
      cause: cause,
      settled: settled,
      order: order,
      visible: visible,
      topLine: top,
      anchorLine: anchor,
    );
  }

  /// Keeps the reader's place when the text reflows: the anchor line (opened
  /// at) returns to its place, or else the topmost visible line stays where
  /// it is on screen (nothing moves while at the very top). Call before the
  /// change; the correction runs after the next frame.
  void keepPlace() {
    final anchor = _anchor;
    if (anchor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          _scrollTo(
            anchor,
            alignment: anchorAlignment,
            cause: ReaderScrollCause.reflow,
          );
        }
      });
      return;
    }
    if (!controller.hasClients || controller.offset <= 0) return;
    final id = topmostLine();
    final before = id == null ? null : _extent(id)?.top;
    if (id == null || before == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final after = _extent(id)?.top;
      if (_disposed || after == null || !controller.hasClients) return;
      final p = controller.position;
      final cause = _cause;
      _cause = ReaderScrollCause.reflow;
      p.jumpTo(
        (p.pixels + after - before).clamp(p.minScrollExtent, p.maxScrollExtent),
      );
      _cause = cause;
    });
  }

  /// Handles the scroll view's notifications: a scroll by hand (a drag, or
  /// any scroll not started here) starts the [quiet] window and drops the
  /// anchor; when a scroll ends, [onSettled] gets the topmost line. Each
  /// is published ([view]) with its cause.
  bool onScroll(
    ScrollNotification n, {
    required void Function(String topLine) onSettled,
  }) {
    if (n.depth != 0) return false;
    // The reader took over a move started here.
    if ((n is UserScrollNotification && n.direction != ScrollDirection.idle) ||
        (n is ScrollStartNotification && n.dragDetails != null) ||
        (n is ScrollUpdateNotification && n.dragDetails != null)) {
      _cause = null;
    }
    final cause = _cause ?? ReaderScrollCause.user;
    if (n is ScrollUpdateNotification) {
      if (cause == ReaderScrollCause.user) {
        quiet.userScrolled(clock.now());
        _anchor = null;
      }
      publish(cause, settled: false);
    } else if (n is ScrollEndNotification) {
      publish(cause);
      final top = topmostLine();
      if (top != null) onSettled(top);
    }
    return false;
  }

  /// Handles the scroll view's size changes (its pane resized, the text
  /// reflowed): what is in view is published again.
  bool onMetrics(ScrollMetricsNotification n) {
    if (n.depth == 0) publish(ReaderScrollCause.reflow);
    return false;
  }

  void dispose() {
    _disposed = true;
    controller.dispose();
    view.dispose();
  }
}

/// [LineScroller.view]: whether anything listens, and a fresh measure when
/// the first listener comes.
class _ViewNotifier extends ValueNotifier<ReaderView> {
  _ViewNotifier(this._onFirstListener) : super(const ReaderView());

  final VoidCallback _onFirstListener;

  bool get listened => hasListeners;

  @override
  void addListener(VoidCallback listener) {
    final first = !hasListeners;
    super.addListener(listener);
    if (first) _onFirstListener();
  }
}
