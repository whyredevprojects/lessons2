import 'package:flutter/services.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../test_keys.dart';

/// Something to do with the items picked in a list ([Picking]).
class PickAction {
  const PickAction({
    required this.label,
    required this.icon,
    required this.onPicked,
  });

  final String label;
  final IconData icon;

  /// Gets the ids picked; true when it was done, which ends the picking.
  final Future<bool> Function(Set<String> ids) onPicked;
}

/// Which of a list's items are picked, and how a list picks them.
abstract interface class Picks {
  /// Whether the list is being picked from: its rows then pick, not open.
  bool get active;
  bool has(String id);
  void toggle(String id);

  /// Starts picking, with [id] picked when given.
  void start([String? id]);
}

/// A list that several items can be picked from, with a bar of [actions]
/// under it while they are. The picks end with the page: nothing stays
/// picked out of sight.
class Picking extends StatefulWidget {
  const Picking({super.key, required this.actions, required this.builder});

  /// With none, the list can't be picked from (the builder gets null).
  final List<PickAction> actions;
  final Widget Function(BuildContext context, Picks? picks) builder;

  @override
  State<Picking> createState() => _PickingState();
}

class _PickingState extends State<Picking> implements Picks {
  Set<String>? _picked;

  @override
  bool get active => _picked != null;

  @override
  bool has(String id) => _picked?.contains(id) ?? false;

  @override
  void start([String? id]) {
    if (id != null) HapticFeedback.selectionClick();
    setState(() => _picked = {...?_picked, ?id});
  }

  @override
  void toggle(String id) => setState(() {
    final picked = {...?_picked};
    if (!picked.remove(id)) picked.add(id);
    _picked = picked;
  });

  void _stop() => setState(() => _picked = null);

  Future<void> _run(PickAction action) async {
    final done = await action.onPicked(_picked ?? const {});
    if (done && mounted) _stop();
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final words = context.l10n;
    return PopScope<Object?>(
      canPop: picked == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stop();
      },
      child: Column(
        children: [
          Expanded(
            child: widget.builder(
              context,
              widget.actions.isEmpty ? null : this,
            ),
          ),
          if (picked != null)
            Material(
              key: TestKeys.pickingBar,
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: words.cancel,
                      onPressed: _stop,
                    ),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(words.selectedCount(picked.length)),
                      ),
                    ),
                    for (final action in widget.actions)
                      TextButton.icon(
                        onPressed: picked.isEmpty ? null : () => _run(action),
                        icon: Icon(action.icon),
                        label: Text(action.label),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A row, or a card, of a list in a [Picking]: a long press starts picking
/// with it, and while its list is picked from it is a checkbox.
class Pickable extends StatelessWidget {
  const Pickable({
    super.key,
    required this.picks,
    required this.id,
    required this.title,
    this.subtitle,
    required this.child,
  });

  /// Null for a list that can't be picked from: always [child].
  final Picks? picks;
  final String id;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final picks = this.picks;
    if (picks == null) return child;
    if (!picks.active) {
      return GestureDetector(onLongPress: () => picks.start(id), child: child);
    }
    final subtitle = this.subtitle;
    return CheckboxListTile(
      key: TestKeys.pickable(id),
      value: picks.has(id),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      onChanged: (_) => picks.toggle(id),
    );
  }
}
