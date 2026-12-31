# goals

Goals for the apps on `app_shell` or `text_shell`: a listener finds a
section, a series or a few classes, sets them as a goal, and goes on with it
from the Goals tab.

- "Set as goal" on any page of the library, "Add to a goal" on a class, and
  "Select" (or a long press) for several items of a page.
- A goal set from a section or a series follows it: a class added to the
  section later is added to the goal, even one that was finished.
- The tab shows each goal, how much is done and left, and a button that goes
  on where the listener stopped. Classes then play one after another.
- A goal's page lists what is left and what is done, marks items by hand,
  and renames or deletes the goal.

```dart
libraryConfigProvider.overrideWithValue(
  LibraryConfig(itemsActions: const [SetGoalAction()], tabs: [goalsTab()]),
),
...goalsOverrides(store: await HiveGoalStore.open()), // after Hive's init
```

`note` in `goalsOverrides` is a line of the app's own under the goals (an offer
to sync them, say).

For goals of a text's chapters, add `text_goals`. See `CLAUDE.md` for the
rules it keeps.
