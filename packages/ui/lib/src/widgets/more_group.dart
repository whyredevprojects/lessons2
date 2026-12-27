import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';
import 'package:l10n/l10n.dart';

import '../test_keys.dart';

/// The end of a list: a "More (N)" toggle row and, once opened, the list's
/// extra items (kept available, but not offered by default), as a list or,
/// with [gridDelegate], a grid.
///
/// A sliver, so its open state survives scrolling it off screen. It starts
/// closed unless [initiallyExpanded]; when that turns true later and the
/// reader has not used the toggle, it opens. It never closes on its own.
/// Callers leave it out when the list has no extras, and pass
/// `collapsible: false` when the list has nothing else (the items are then
/// shown with no toggle).
class SliverMoreGroup extends StatefulWidget {
  const SliverMoreGroup({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.gridDelegate,
    this.label,
    this.initiallyExpanded = false,
    this.collapsible = true,
    this.onExpandedChanged,
    this.togglePadding = EdgeInsets.zero,
    this.itemsPadding = EdgeInsets.zero,
  }) : assert(itemCount > 0);

  /// The number of extra items (more than zero).
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Lays the items out as a grid; null lays them out as a list.
  final SliverGridDelegate? gridDelegate;

  /// The toggle's text (null: "More"); the count is appended ("More (2)").
  final String? label;
  final bool initiallyExpanded;

  /// False shows the items with no toggle.
  final bool collapsible;
  final ValueChanged<bool>? onExpandedChanged;
  final EdgeInsetsGeometry togglePadding;
  final EdgeInsetsGeometry itemsPadding;

  @override
  State<SliverMoreGroup> createState() => _SliverMoreGroupState();
}

class _SliverMoreGroupState extends State<SliverMoreGroup> {
  late bool _expanded = widget.initiallyExpanded;

  /// Whether the reader has used the toggle (then nothing else opens it).
  bool _touched = false;

  @override
  void didUpdateWidget(SliverMoreGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_touched && widget.initiallyExpanded && !oldWidget.initiallyExpanded) {
      _expanded = true;
    }
  }

  void _toggle() {
    setState(() {
      _touched = true;
      _expanded = !_expanded;
    });
    widget.onExpandedChanged?.call(_expanded);
  }

  Widget _items() {
    final delegate = widget.gridDelegate;
    final sliver = delegate == null
        ? SliverList.builder(
            itemCount: widget.itemCount,
            itemBuilder: widget.itemBuilder,
          )
        : SliverGrid.builder(
            gridDelegate: delegate,
            itemCount: widget.itemCount,
            itemBuilder: widget.itemBuilder,
          );
    return SliverPadding(padding: widget.itemsPadding, sliver: sliver);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.collapsible) return _items();
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: widget.togglePadding,
          sliver: SliverToBoxAdapter(
            child: _MoreToggle(
              label: widget.label ?? context.l10n.more,
              count: widget.itemCount,
              expanded: _expanded,
              onTap: _toggle,
            ),
          ),
        ),
        if (_expanded) _items(),
      ],
    );
  }
}

class _MoreToggle extends StatelessWidget {
  const _MoreToggle({
    required this.label,
    required this.count,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Semantics(
          key: TestKeys.moreGroupToggle,
          container: true,
          button: true,
          expanded: expanded,
          label: context.l10n.moreItems(label, count),
          onTap: onTap,
          excludeSemantics: true,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Icon(Icons.expand_more, color: color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$label ($count)',
                      style: theme.textTheme.titleSmall?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A strip at the top of a page of extra content (an item listed under
/// "More", or anything under one), for readers who reach it from a
/// favorite, a recent or a link, with no list around it to say so.
class ExtraContentNotice extends StatelessWidget {
  const ExtraContentNotice({Key? key, this.message})
    : super(key: key ?? TestKeys.extraContentNotice);

  /// Null for the usual words.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final message = this.message ?? context.l10n.extraNotice;
    return Semantics(
      container: true,
      label: message,
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _previewList({required bool expanded, SliverGridDelegate? grid}) =>
    MaterialApp(
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverList.builder(
              itemCount: 3,
              itemBuilder: (_, i) => ListTile(title: Text('Item ${i + 1}')),
            ),
            SliverMoreGroup(
              itemCount: 2,
              initiallyExpanded: expanded,
              gridDelegate: grid,
              togglePadding: const EdgeInsets.symmetric(horizontal: 16),
              itemsPadding: const EdgeInsets.symmetric(horizontal: 16),
              itemBuilder: (_, i) => grid == null
                  ? ListTile(title: Text('Older item ${i + 1}'))
                  : Card(child: Center(child: Text('Older item ${i + 1}'))),
            ),
          ],
        ),
      ),
    );

@Preview(name: 'SliverMoreGroup - collapsed')
Widget previewMoreGroupCollapsed() => _previewList(expanded: false);

@Preview(name: 'SliverMoreGroup - expanded')
Widget previewMoreGroupExpanded() => _previewList(expanded: true);

@Preview(name: 'SliverMoreGroup - grid')
Widget previewMoreGroupGrid() => _previewList(
  expanded: true,
  grid: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    childAspectRatio: 3 / 2,
  ),
);

@Preview(name: 'ExtraContentNotice')
Widget previewExtraContentNotice() => const MaterialApp(
  home: Scaffold(
    body: Padding(padding: EdgeInsets.all(16), child: ExtraContentNotice()),
  ),
);
