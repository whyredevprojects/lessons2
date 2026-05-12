# TODO — non-urgent cleanups

Items surfaced by reviews that aren't urgent. Pulled from here when scheduling cleanup work.

## Resilience

- **Cycle detection in navigation tree walks.** `progress_providers.dart`'s
  `_lecturesUnderTag` (and any future tree walker) recurses on `SubTagChild`
  with no `visited` set. If two tags reference each other (data bug, but
  plausible) the walk infinite-loops. Pass a `Set<String>` of seen tag IDs
  and short-circuit. Same shape applies to any other tree walker we add.

## UX

- **Nav long-press: gesture arena & touch area.** `AppScaffold` currently
  wraps each `NavigationDestination` / `NavigationRailDestination` in a
  `GestureDetector` to capture long-press for "set start screen". On the
  rail the gesture is attached only to the icon, so the hit area is thin
  on tablets. And the outer `GestureDetector` sits above the destination's
  internal `InkWell`, so tap and long-press compete in the gesture arena
  (occasional swallowed taps). Replace with a custom destination shell
  that owns a single `InkWell` exposing both `onTap` and `onLongPress`,
  covering the full destination cell.
