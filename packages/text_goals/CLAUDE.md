# CLAUDE.md — packages/text_goals

Goals of a text's chapters: a `GoalKind` for [`goals`](../goals/CLAUDE.md)
and a `ReaderPlugin` for [`text_shell`](../text_shell/CLAUDE.md). It builds
on those two seams and nothing under either's `src/`.

## Boundaries and invariants

- **A chapter is done when the reader says so**, at its end in the reader or
  on the goal's page. Never by scrolling or by hearing a class: neither is
  learning it. When the goal's teacher's classes on a chapter were all heard,
  the reader is asked.
- A goal of a part of the text follows it (`partChaptersProvider` in
  text_shell); one of chapters picked stays as picked.
- One mark for a chapter, whatever goals it is in.
- **Going on opens the chapter at the line last read and plays nothing.**
  Listening is a button of its own, offered where the goal's teacher has a
  class not yet heard.
- **The teacher is the goal's**, optional, and becomes the reader's when the
  goal is gone on with. Time left is that teacher's classes only; with no
  teacher none is shown, since any number would be a guess.
- **One course for each chapter** (`teacher_plans.dart`): who taught a sefer
  three times would otherwise triple the time left. The one that reaches the
  most of the goal's chapters is taken.
- A teacher who stands apart (`ChapterClass.apart`: the Rebbe) is first in
  the list and not counted beside the others.
- `ClassesOfChapter` says who has classes on a chapter. The default opens each
  chapter's alignments; an app of many chapters answers from its index.
- The Hive box and its keys (chapter keys) are on users' devices: never
  rename them.

## Testing

`test/text_goals_test.dart` goes through it on the real text shell, with the
fakes of `text_shell_testing.dart`.
