import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';
import '../utils/responsive_utils.dart';

/// A tab of a class's page, beside the player: something an app adds about
/// the class (its summary, its chapters).
final class LectureTab {
  const LectureTab({
    required this.id,
    required this.label,
    required this.slivers,
    this.floating,
  });

  /// Unique on the page; the chosen tab stays chosen by it as tabs come
  /// and go.
  final String id;

  final String label;

  /// The tab's content, as slivers of the page's own scroll view (so a long
  /// list can be lazy). The page pads them; they bring no scroll view.
  final List<Widget> Function(BuildContext context) slivers;

  /// Floats over the bottom of the tab while it is the one shown (a button
  /// that comes and goes, say).
  final WidgetBuilder? floating;
}

/// Lays out a class's page with [tabs] under its player ([lead]), all in
/// one scroll view with the tab bar pinned; beside it on a wide screen.
class LectureTabsView extends StatefulWidget {
  const LectureTabsView({
    super.key,
    required this.lead,
    required this.playButtonKey,
    required this.tabs,
    this.onPlayerHidden,
  });

  /// The class's title, player and details.
  final Widget lead;

  /// The key, inside [lead], of what must stay in reach: the row with
  /// play / pause.
  final GlobalKey playButtonKey;

  /// At least one. The same list means the same content: it is not built
  /// again as the page around it follows the player.
  final List<LectureTab> tabs;

  /// Called when play / pause scrolls out of view, with a function that
  /// brings it back, and with null when it is in view again.
  final ValueChanged<VoidCallback?>? onPlayerHidden;

  @override
  State<LectureTabsView> createState() => _LectureTabsViewState();
}

class _LectureTabsViewState extends State<LectureTabsView>
    with TickerProviderStateMixin {
  /// The scroll view that holds [LectureTabsView.lead].
  final _scroll = ScrollController();
  final _tabBarKey = GlobalKey();
  late TabController _controller = _newController(0);
  late Widget _content = _TabContent(widget.tabs[0]);
  bool _playerHidden = false;

  TabController _newController(int index) => TabController(
    length: widget.tabs.length,
    initialIndex: index,
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_checkPlayer);
  }

  @override
  void didUpdateWidget(LectureTabsView old) {
    super.didUpdateWidget(old);
    if (identical(old.tabs, widget.tabs)) return;
    final ids = [for (final t in widget.tabs) t.id];
    final oldIds = [for (final t in old.tabs) t.id];
    if (!listEquals(ids, oldIds)) {
      final index = ids.indexOf(oldIds[_controller.index]);
      _controller.dispose();
      _controller = _newController(index < 0 ? 0 : index);
    }
    _content = _TabContent(widget.tabs[_controller.index]);
  }

  @override
  void dispose() {
    if (_playerHidden) widget.onPlayerHidden?.call(null);
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _checkPlayer() {
    final row = widget.playButtonKey.currentContext?.findRenderObject();
    if (row == null || !row.attached || !_scroll.hasClients) return;
    // Where the row's end would be at the top of the view: past it, the row
    // is gone.
    final end =
        RenderAbstractViewport.of(row).getOffsetToReveal(row, 0).offset +
        (row as RenderBox).size.height;
    final hidden = _scroll.offset >= end;
    if (hidden == _playerHidden) return;
    _playerHidden = hidden;
    widget.onPlayerHidden?.call(hidden ? _showPlayer : null);
  }

  void _showPlayer() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  /// Shows the tapped tab from its start, when the last one was scrolled.
  void _onTab(int _) {
    final bar = _tabBarKey.currentContext?.findRenderObject();
    if (bar is RenderSliver && _scroll.hasClients) {
      final start = bar.constraints.precedingScrollExtent;
      if (_scroll.offset > start) _scroll.jumpTo(start);
    }
    setState(() => _content = _TabContent(widget.tabs[_controller.index]));
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = screenSizeOf(context);
    final hPad = horizontalPaddingFor(screenSize);
    final tab = widget.tabs[_controller.index];
    final tabBar = TabBar(
      key: TestKeys.lectureTabs,
      controller: _controller,
      isScrollable: widget.tabs.length > 4,
      onTap: _onTab,
      tabs: [
        for (final t in widget.tabs)
          Tab(key: TestKeys.lectureTab(t.id), text: t.label),
      ],
    );
    Widget withFloating(Widget scrollView) => Stack(
      children: [
        Positioned.fill(child: scrollView),
        if (tab.floating case final floating?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: KeyedSubtree(
                key: ValueKey(tab.id),
                child: Builder(builder: floating),
              ),
            ),
          ),
      ],
    );
    final content = SliverPadding(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 32),
      sliver: _content,
    );

    if (screenSize == ScreenSize.expanded) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _watched(
                  SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsets.all(hPad),
                    child: widget.lead,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    tabBar,
                    Expanded(
                      child: withFloating(
                        CustomScrollView(
                          key: ValueKey(tab.id),
                          primary: false,
                          slivers: [content],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return withFloating(
      _watched(
        CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(hPad),
              sliver: SliverToBoxAdapter(child: widget.lead),
            ),
            PinnedHeaderSliver(
              key: _tabBarKey,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                child: tabBar,
              ),
            ),
            content,
          ],
        ),
      ),
    );
  }

  /// Checks the player again when the view or its content changes size, not
  /// only as it scrolls.
  Widget _watched(Widget scrollView) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) {
          if (n.depth == 0) _checkPlayer();
          return false;
        },
        child: scrollView,
      );
}

class _TabContent extends StatelessWidget {
  _TabContent(this.tab) : super(key: ValueKey(tab.id));

  final LectureTab tab;

  @override
  Widget build(BuildContext context) =>
      SliverMainAxisGroup(slivers: tab.slivers(context));
}
