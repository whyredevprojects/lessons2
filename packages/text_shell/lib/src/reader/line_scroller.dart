import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import 'reader_model.dart';

/// Scrolls and measures the reader's text: which lines are in view, the
/// topmost one, bringing a line into view, and keeping the reader's place
/// when the text reflows.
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

  /// The line opened at, kept in place across reflows (fonts arriving)
  /// until the reader scrolls.
  String? _anchor;
  int _programmatic = 0;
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

  /// Whether [lineId] is wholly in view (null when unknown). A line taller
  /// than the view is in view when it fills it from its top.
  bool? isVisible(String lineId) {
    final e = _extent(lineId);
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

  /// The first line whose bottom is below the viewport's top.
  String? topmostLine() {
    for (final id in order) {
      final e = _extent(id);
      if (e != null && e.bottom > 8) return id;
    }
    return null;
  }

  Future<void> _scrollTo(
    String lineId, {
    required double alignment,
    bool animate = false,
  }) async {
    final context = _lineKeys[lineId]?.currentContext;
    if (context == null) return;
    _programmatic++;
    try {
      await Scrollable.ensureVisible(
        context,
        alignment: alignment,
        duration: animate ? const Duration(milliseconds: 450) : Duration.zero,
        curve: Curves.easeInOut,
      );
    } finally {
      _programmatic--;
    }
  }

  /// Brings [lineId] to the middle of the view, animated, unless it is
  /// already wholly in view: following a class, or going to one just
  /// chosen.
  void bringIntoView(String lineId) {
    if (isVisible(lineId) == true) return;
    _anchor = null;
    _scrollTo(lineId, alignment: 0.5, animate: true);
  }

  /// Opens the text at [lineId] (a quarter down) and keeps it there across
  /// reflows until the reader scrolls.
  void openAt(String lineId) {
    _anchor = lineId;
    _scrollTo(lineId, alignment: anchorAlignment);
  }

  /// Keeps the reader's place when the text reflows: the anchor line (opened
  /// at) returns to its place, or else the topmost visible line stays where
  /// it is on screen (nothing moves while at the very top). Call before the
  /// change; the correction runs after the next frame.
  void keepPlace() {
    final anchor = _anchor;
    if (anchor != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) _scrollTo(anchor, alignment: anchorAlignment);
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
      _programmatic++;
      p.jumpTo(
        (p.pixels + after - before).clamp(p.minScrollExtent, p.maxScrollExtent),
      );
      _programmatic--;
    });
  }

  /// Handles the scroll view's notifications: a scroll by hand (a drag, or
  /// any scroll not started here) starts the [quiet] window and drops the
  /// anchor; when a scroll ends, [onSettled] gets the topmost line.
  bool onScroll(
    ScrollNotification n, {
    required void Function(String topLine) onSettled,
  }) {
    if (n.depth != 0) return false;
    if (n is ScrollUpdateNotification &&
        (n.dragDetails != null || _programmatic == 0)) {
      quiet.userScrolled(clock.now());
      _anchor = null;
    } else if (n is ScrollEndNotification) {
      final top = topmostLine();
      if (top != null) onSettled(top);
    }
    return false;
  }

  void dispose() {
    _disposed = true;
    controller.dispose();
  }
}
