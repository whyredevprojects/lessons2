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

With "Study guide view" on in the reading options and a guide for the
chapter, the reader's body splits: the text above (a third, by default)
and the guide below on phones, the guide on the left and the text on the
right on wide screens, with a draggable divider. The guide is a lazy list
(sections, passages with their translation phrase by phrase, the class's
blocks drawn by kind) that follows the class block by block, pauses while
the reader scrolls it ("Now playing" brings it back), and plays the class
from any block's play button. See `CLAUDE.md` for its boundaries and
`docs/study-guide-view.md` for the design.
