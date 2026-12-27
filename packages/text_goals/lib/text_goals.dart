/// Goals of a text, chapter by chapter, with a teacher's classes or without.
///
/// An app adds [TextGoalsPlugin] to its reader's plugins and [ChapterGoals]
/// to the kinds of its `goalsOverrides`.
library;

export 'src/chapter_goals.dart' show ChapterGoals;
export 'src/chapter_marks.dart'
    show
        ChapterMarksStore,
        HiveChapterMarksStore,
        MemoryChapterMarksStore,
        chapterMarksProvider;
export 'src/teacher_plans.dart' show ChapterClass, ClassesOfChapter;
export 'src/text_goals_plugin.dart' show TextGoalsPlugin;
