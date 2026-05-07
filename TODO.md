# TODO — non-urgent cleanups

Items surfaced by reviews that aren't urgent. Pulled from here when scheduling cleanup work.

## Resilience

- **Cycle detection in navigation tree walks.** `progress_providers.dart`'s
  `_lecturesUnderTag` (and any future tree walker) recurses on `SubTagChild`
  with no `visited` set. If two tags reference each other (data bug, but
  plausible) the walk infinite-loops. Pass a `Set<String>` of seen tag IDs
  and short-circuit. Same shape applies to any other tree walker we add.
