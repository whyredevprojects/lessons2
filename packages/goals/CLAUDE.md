# CLAUDE.md — packages/goals

Goals: what a listener sets out to learn, how far they are, and a way to go
on with it the next day. It replaced an automatic progress page nobody had
asked for: here nothing is counted that the listener didn't choose. Built on
`app_shell`'s seams; `app_core` and the shells know nothing of goals.

## Boundaries and invariants

- **A goal is a fixed list**, named and in order, made when it is set. A page
  that gets classes later doesn't move its end away. An item gone from the
  catalog stays, says so, and is gone past.
- **What an item is belongs to a `GoalKind`**: what its ids name, what done
  means, how to go on, what can be chosen for it. Classes are the kind here;
  a text's chapters are [`text_goals`](../text_goals/CLAUDE.md). The store,
  tab, page and sheet are the same for every kind, and name none.
- **Done is the item's own state, not the goal's.** A class heard to its end
  is done in every goal it is in, and deleting a goal undoes nothing.
- **Going on** starts from what was last finished since the goal was set, so
  that who starts in the middle isn't sent back; one left in the middle comes
  first. It plays at once and stays on the tab.
- **Autoplay goes through the goal** the listener last played from
  (`GoalQueue`, app_core's `LectureQueue`), while the class playing is in it,
  and stops at its end. Automatic downloads follow the same rule.
- **A status asks the catalog for one class only** (the next): lengths are
  kept in the goal, because looking a class up can be slow and a goal can
  have a thousand.
- **Few numbers, on purpose**: done of total, what is left, the last 7 days
  (hidden at none). No streaks, pace, percentages or badges. "Done up to
  here" marks a time long ago, so it isn't counted as this week's.
- On users' devices, never to be renamed: the Hive box and its keys, the
  kinds' ids, and the tab's name, which is that of the page it replaced so
  that a start screen saved then still opens.
- `classesUnderProvider` says which classes a page has under it. The default
  walks the catalog; an app whose pages cross each other overrides it.

No code generation: plain Riverpod providers.

## Testing

`test/goals_test.dart` has the rules, `test/goals_app_test.dart` the taps, on
the real lecture shell with fake audio.
