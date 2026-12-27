# text_goals

Goals of a text, chapter by chapter: a whole book, a part of it, or chapters
picked from its contents, with a teacher's classes or without.

```dart
textReaderOverrides( // or textShellOverrides
  source: ...,
  plugins: [TextGoalsPlugin(marks: await HiveChapterMarksStore.open())],
),
...goalsOverrides(
  store: await HiveGoalStore.open(),
  kinds: const [ClassGoals(), ChapterGoals()],
),
```

See `CLAUDE.md` for the rules it keeps.
