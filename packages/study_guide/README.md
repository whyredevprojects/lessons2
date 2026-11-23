# study_guide

The study guide view for the text shell (`packages/text_shell`): a
teacher's study guides of Shaar HaYichud beside the book's text. The top of the reader keeps the original text; the rest is
the study guide of the chapter for the playing class, scrolling on its
own, highlighting where the class is, and playing the class from any
block's moment.

The guides are published by shaar-hayichud-sections in two editions: the
public one under `/data/v1/study/` (the series whose teacher allowed
publication, Rabbi Walters' today) and an unlisted export of every series
under `/data/study-beta/v1/study/` (Rabbi Markel's too), in the same
shape. The app reads both with the published `shaar_hayichud_data` models
and caches them in its own box.

An app adds `StudyGuidePlugin(source: PublishedStudySource(...))` to the
`plugins` of `textShellOverrides`. The source reads the public edition
unless given `edition: StudyEdition.beta`, which an app does only under
`if (studyBetaEnabled)` (`packages/feature_flags`), so only the closed beta
and branch previews contain it.

With "Study guide view" on in the reading options and a guide for the
chapter, the reader's body splits: the text above (a third, by default)
and the guide below on phones, the guide on the left and the text on the
right on wide screens, with a draggable divider. The guide is a lazy list
(sections, passages with their translation phrase by phrase, the class's
blocks drawn by kind) that follows the class block by block, pauses while
the reader scrolls it ("Now playing" brings it back), and plays the class
from any block's play button. See `CLAUDE.md` for its boundaries and
`docs/study-guide-view.md` for the design.
