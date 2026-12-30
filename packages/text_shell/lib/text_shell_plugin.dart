/// The text shell's seam for per-app features. A package that changes how
/// the book is read (its layout, a companion pane, its own reading options
/// and preferences) builds on this library and `text_shell.dart`, never on
/// `src/`; an app passes its extensions to `textShellOverrides`.
library;

// The types of TextShellExtension.settings and .overrides.
export 'package:app_shell/lecture_library.dart' show SettingsRow;
export 'package:flutter_riverpod/misc.dart' show Override;

export 'src/plugin/chapters_action.dart' show ChapterPick, ChaptersAction;
export 'src/plugin/plain_text_layout.dart';
export 'src/plugin/text_extension.dart';
export 'src/plugin/text_pref.dart';
export 'src/reader/line_scroller.dart';
export 'src/reader/line_view.dart'
    show
        ReaderLineView,
        ClassStartRow,
        LineClassStart,
        LinePlayButton,
        ListenableSelector,
        classStartLabel,
        readerAccent;
export 'src/reader/paragraph_text.dart';
export 'src/reader/reader_colors.dart' show ReaderColors;
export 'src/reader/reader_model.dart'
    show ChapterFollowIndex, ScrollQuiet, secondsOf, durationOfSeconds;
export 'src/reader/reader_providers.dart'
    show
        chapterFollowIndexProvider,
        readerCurrentSpanProvider,
        readerFollowedSpanProvider,
        readerTeacherProvider,
        readerClassChoiceProvider,
        ReaderClassChoice,
        ClassStart,
        classStartAt;
export 'src/text/chapter_lines.dart'
    show
        ReaderLine,
        cleanLineOffset,
        cleanLineText,
        TextGroup,
        chapterParagraphs;
export 'src/text/fonts.dart' show hebrewStyle;
