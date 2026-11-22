# study_guide

The study guide view for the text shell (`packages/text_shell`), for the
closed beta: Rabbi Markel's study guides of Shaar HaYichud beside the
book's text. The top of the reader keeps the original text; the rest is
the study guide of the chapter for the playing class, scrolling on its
own, highlighting where the class is, and playing the class from any
block's moment.

The guides are published by shaar-hayichud-sections, unlisted, under
`/data/study-beta/` on the site; the app caches them in its own box.

An app adds `StudyGuidePlugin(source: PublishedStudySource(...))` to the
`plugins` of `textShellOverrides`, only under `if (studyGuideEnabled)`
(`packages/feature_flags`), so no other build contains it.

So far the package has the data, the now-playing logic and its
providers; the pane and its reading option come next. See `CLAUDE.md` for
its boundaries and `docs/study-guide-view.md` for the design.
